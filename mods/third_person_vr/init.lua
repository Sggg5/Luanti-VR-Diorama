-- Luanti-VR third-person starter mod
-- Add this folder to <game>/mods/ (e.g., Mineclonia/mods/third_person_vr)
-- or to the world's worldmods/ directory. Server-side: works in singleplayer too.
--
-- Uses the camera control API (PR #15796): player:set_camera({mode = "third"})
-- keeps the camera in third person; the VR build also enforces the sandbox
-- camera client-side while vr_sandbox is enabled.

local function apply_third_person(player, tag)
	if not player or not player:is_player() then
		return
	end
	if type(player.set_camera) ~= "function" then
		return
	end
	local ok, err = pcall(player.set_camera, player, {mode = "third"})
	if ok then
		core.log("action", "[third_person_vr] camera locked to third person" ..
				(tag and (" (" .. tag .. ")") or ""))
	else
		core.log("error", "[third_person_vr] set_camera failed: " .. tostring(err))
	end
end

minetest.register_on_joinplayer(function(player)
	-- Delay slightly so the client camera is initialized before forcing the mode.
	minetest.after(0.5, apply_third_person, player, "join")
	minetest.after(2.0, apply_third_person, player, "join+2")
end)

minetest.register_on_respawnplayer(function(player)
	minetest.after(0.2, apply_third_person, player, "respawn")
end)

-- Re-assert the lock if something reset the camera (e.g. reconnect/respawn).
local timer = 0
minetest.register_globalstep(function(dtime)
	timer = timer + dtime
	if timer < 1.0 then
		return
	end
	timer = 0
	for _, player in ipairs(minetest.get_connected_players()) do
		local ok, cam = pcall(function() return player:get_camera() end)
		if ok and (not cam or cam.mode ~= "third") then
			apply_third_person(player, "reassert")
		end
	end
end)

-- Bow aiming follows the VR pointer in sandbox mode (no-op elsewhere)
dofile(minetest.get_modpath(minetest.get_current_modname()) .. "/bow_aim.lua")
