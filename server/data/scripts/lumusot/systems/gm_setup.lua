-- LumusOT — Comando GM de Setup Rápido na Base Padrão (!lumusot_setup)
-- Invoca os 7 NPCs do LumusOT em volta da posição atual do GM para testes imediatos
-- sem precisar editar o mapa .otbm no RME antes do primeiro teste.

local setupTalk = TalkAction("!lumusot_setup")

local MVP_NPCS = {
	{ name = "Oraculo de Selecao", dx = 0, dy = -2 },
	{ name = "Mestre Vaelen", dx = 2, dy = -2 },
	{ name = "Guarda-Portoes Bram", dx = -2, dy = -2 },
	{ name = "Alfaiate Clara", dx = 2, dy = 0 },
	{ name = "Curandeira Elena", dx = -2, dy = 0 },
	{ name = "Condutor Silas", dx = 0, dy = 2 },
	{ name = "Arquimestre Doran", dx = 2, dy = 2 },
	{ name = "Professora Lyra", dx = -2, dy = 2 },
	{ name = "Professor Ignazio", dx = 4, dy = -2 },
	{ name = "Professora Selene", dx = 4, dy = 0 },
}

function setupTalk.onSay(player, words, param)
	if not player:getGroup():getAccess() then
		player:sendCancelMessage("Apenas administradores/GMs podem executar !lumusot_setup.")
		return false
	end

	local origin = player:getPosition()
	local spawned = 0
	for _, entry in ipairs(MVP_NPCS) do
		local pos = Position(origin.x + entry.dx, origin.y + entry.dy, origin.z)
		local npc = Game.createNpc(entry.name, pos)
		if npc then
			pos:sendMagicEffect(CONST_ME_TELEPORT)
			spawned = spawned + 1
		end
	end

	player:sendTextMessage(
		MESSAGE_EVENT_ADVANCE,
		string.format("[LumusOT] Setup concluído: %d/%d NPCs invocados ao seu redor.", spawned, #MVP_NPCS)
	)
	return false
end

setupTalk:separator(" ")
setupTalk:groupType("god")
setupTalk:register()
