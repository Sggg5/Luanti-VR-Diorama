-- VR sandbox bow aiming: shoot arrows along the controller's aim ray.
-- Uses core.get_vr_aim() (only present in the VR build while the tabletop
-- sandbox view is active). Falls back to the stock behaviour otherwise.
--
-- Also lets the right trigger (LMB, normally "dig") draw and fire the bow in
-- VR: the stock bow only listens to RMB (left trigger / right grip in VR),
-- so pressing the natural trigger just punched the air. Both triggers work.

local BOW_CHARGE_TIME_HALF_US = 200000
local BOW_CHARGE_TIME_FULL_US = 500000
local BOW_DURABILITY = 385

local function log(msg)
	core.log("action", "[third_person_vr] " .. msg)
end

local function get_vr_aim()
	if type(core.get_vr_aim) ~= "function" then
		return nil
	end
	local ok, aim = pcall(core.get_vr_aim)
	if ok and type(aim) == "table" and aim.origin and aim.dir then
		return aim
	end
	return nil
end

local function shoot_along_aim(player, power, is_critical, aim)
	local name = player:get_player_name()
	local wielded = player:get_wielded_item()
	local arrow_stack, arrow_stack_id = mcl_bows.get_arrow_stack_for_bow(player)
	local has_infinity = mcl_enchanting.has_enchantment(wielded, "infinity")
	local arrow_itemstring
	if core.is_creative_enabled(name) then
		if arrow_stack then
			arrow_itemstring = arrow_stack:to_string()
		else
			arrow_itemstring = "mcl_bows:arrow"
		end
	else
		if not arrow_stack then
			return false
		end
		arrow_itemstring = arrow_stack:to_string()
		if not (has_infinity and core.get_item_group(arrow_stack:get_name(), "ammo_bow_regular") > 0) then
			arrow_stack:take_item()
		end
		player:get_inventory():set_stack("main", arrow_stack_id, arrow_stack)
	end
	if not arrow_itemstring then
		return false
	end
	local d = aim.dir
	local len = math.sqrt(d.x * d.x + d.y * d.y + d.z * d.z)
	if len < 1e-6 then
		return false
	end
	local dir = { x = d.x / len, y = d.y / len, z = d.z / len }
	-- Start a little in front of the character so the arrow never spawns
	-- inside the block the head is in.
	local o = aim.origin
	local pos = {
		x = o.x + dir.x * 0.6,
		y = o.y + dir.y * 0.6,
		z = o.z + dir.z * 0.6,
	}
	local yaw = math.atan2(-dir.x, dir.z)
	local arrow = ItemStack(arrow_itemstring)
	arrow:set_count(1)
	mcl_bows.shoot_arrow(arrow:to_string(), pos, dir, yaw, player, power, nil,
			is_critical, wielded, not has_infinity)
	return true
end

local function hook()
	if not (mcl_bows and mcl_bows.player_shoot and mcl_bows.shoot_arrow and mcl_enchanting) then
		return
	end
	if mcl_bows._vr_aim_hooked then
		return
	end
	mcl_bows._vr_aim_hooked = true
	local stock_player_shoot = mcl_bows.player_shoot
	function mcl_bows.player_shoot(player, wielditem, usetime_us)
		local aim = get_vr_aim()
		if not aim or not player or not player:is_player() then
			if player and player:is_player() then
				log("stock bow shot (no VR aim)")
			end
			return stock_player_shoot(player, wielditem, usetime_us)
		end
		local charge = math.max(math.min(usetime_us, BOW_CHARGE_TIME_FULL_US), 0)
		local power = math.max(math.min(charge / BOW_CHARGE_TIME_FULL_US, 1), 0)
		local is_critical = charge >= BOW_CHARGE_TIME_FULL_US
		local enchanted = mcl_enchanting.is_enchanted(wielditem:get_name())
		local ok, shot = pcall(shoot_along_aim, player, power, is_critical, aim)
		if not ok then
			log("VR bow shot error: " .. tostring(shot))
			return
		end
		log(string.format("VR bow shot power=%.2f hit=%s", power, tostring(shot)))
		if enchanted then
			wielditem:set_name("mcl_bows:bow_enchanted")
		else
			wielditem:set_name("mcl_bows:bow")
		end
		if shot and not core.is_creative_enabled(player:get_player_name()) then
			local durability = BOW_DURABILITY
			local unbreaking = mcl_enchanting.get_enchantment(wielditem, "unbreaking")
			if unbreaking > 0 then
				durability = durability * (unbreaking + 1)
			end
			wielditem:add_wear(65535 / durability)
		end
		player:set_wielded_item(wielditem)
	end
	core.log("action", "[third_person_vr] bow aiming follows the VR pointer")

	-- Right trigger / LMB charging in VR sandbox (stock bow only handles RMB)
	local vr_charge = {}
	local function is_bow_idle(n)
		return n == "mcl_bows:bow" or n == "mcl_bows:bow_enchanted"
	end
	local function is_bow_stage(n)
		return n == "mcl_bows:bow_0" or n == "mcl_bows:bow_1" or n == "mcl_bows:bow_2"
			or n == "mcl_bows:bow_0_enchanted" or n == "mcl_bows:bow_1_enchanted"
			or n == "mcl_bows:bow_2_enchanted"
	end
	local function charge_stage(vr_start, enchanted)
		local t = core.get_us_time() - vr_start
		local suffix = enchanted and "_enchanted" or ""
		if t >= BOW_CHARGE_TIME_FULL_US then
			return "mcl_bows:bow_2" .. suffix
		elseif t >= BOW_CHARGE_TIME_HALF_US then
			return "mcl_bows:bow_1" .. suffix
		end
		return "mcl_bows:bow_0" .. suffix
	end

	if controls and controls.register_on_hold and controls.register_on_release then
		controls.register_on_hold(function(player, key)
			if key ~= "LMB" or not player or not player:is_player() then
				return
			end
			if not get_vr_aim() then
				return -- not in the VR sandbox view: leave stock behaviour alone
			end
			local name = player:get_player_name()
			local wielded = player:get_wielded_item()
			local wname = wielded:get_name()
			if vr_charge[name] == nil then
				if not is_bow_idle(wname) then
					return
				end
				if not (core.is_creative_enabled(name) or
						mcl_bows.get_arrow_stack_for_bow(player)) then
					return
				end
				local enchanted = mcl_enchanting.is_enchanted(wname)
				vr_charge[name] = core.get_us_time()
				wielded:set_name("mcl_bows:bow_0" .. (enchanted and "_enchanted" or ""))
				player:set_wielded_item(wielded)
				log("LMB charge start")
			elseif is_bow_stage(wname) then
				local enchanted = mcl_enchanting.is_enchanted(wname)
				local stage = charge_stage(vr_charge[name], enchanted)
				if stage ~= wname then
					wielded:set_name(stage)
					player:set_wielded_item(wielded)
				end
			else
				vr_charge[name] = nil
			end
		end)
		controls.register_on_release(function(player, key)
			if key ~= "LMB" then
				return
			end
			if not player or not player:is_player() then
				return
			end
			local name = player:get_player_name()
			local start = vr_charge[name]
			if start == nil then
				return
			end
			vr_charge[name] = nil
			local wielded = player:get_wielded_item()
			if not (is_bow_idle(wielded:get_name()) or is_bow_stage(wielded:get_name())) then
				return
			end
			local charge = core.get_us_time() - start
			log(string.format("LMB release charge=%dus", charge))
			mcl_bows.player_shoot(player, wielded, charge)
		end)
		core.register_on_leaveplayer(function(player)
			if player and player:is_player() then
				vr_charge[player:get_player_name()] = nil
			end
		end)
	end

	-- One-off diagnostics: is the engine aim ray visible to the mod?
	local function diag(tag)
		if not (core.get_vr_aim) then
			log(tag .. " get_vr_aim: API missing")
			return
		end
		local aim = get_vr_aim()
		if aim then
			log(string.format("%s get_vr_aim: ok origin=(%.2f,%.2f,%.2f) dir=(%.2f,%.2f,%.2f)",
					tag, aim.origin.x, aim.origin.y, aim.origin.z,
					aim.dir.x, aim.dir.y, aim.dir.z))
		else
			log(tag .. " get_vr_aim: nil")
		end
	end
	minetest.after(4, function() diag("t4") end)
	core.register_on_joinplayer(function(player)
		minetest.after(8, function() diag("join+8") end)
	end)
end

minetest.after(0, hook)
