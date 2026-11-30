local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Core = require(RS:WaitForChild("Core"))

local ADMINS = {}
ADMINS[game.CreatorId] = true

local function isAdmin(p)
	return p.UserId == game.CreatorId or ADMINS[p.UserId] == true
end

Players.PlayerAdded:Connect(function(p)
	p.Chatted:Connect(function(msg)
		if not isAdmin(p) then return end
		local cmd, arg = string.match(msg, "^!(%a+)%s*(%d*)")
		if not cmd then return end
		local d = Core.Data[p.UserId]
		if not d then return end
		if cmd == "give" and tonumber(arg) then
			d.Coins += tonumber(arg)
			Core.Notify(p, "Админ-команда: +" .. arg .. " монет")
			Core.Sync(p)
		elseif cmd == "reset" then
			Core.Data[p.UserId] = Core.Defaults()
			Core.Sync(p)
			Core.Notify(p, "Админ-команда: прогресс сброшен")
		elseif cmd == "save" then
			for _, pl in Players:GetPlayers() do Core.Save(pl) end
			Core.Notify(p, "Админ-команда: все данные сохранены")
		elseif cmd == "event" then
			for _, pl in Players:GetPlayers() do
				local dd = Core.Data[pl.UserId]
				if dd then dd.Extra = dd.Extra or {}; dd.Extra.ServerFrenzy = os.time() + 60 end
				Core.Notify(pl, "Админ запустил лихорадку сервера на 60 сек!")
			end
		end
	end)
end)
