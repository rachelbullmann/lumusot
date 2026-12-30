if not LUMUSOT then
	dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua")
end

-- LumusOT — Sistema de Ordens (60001) e Vocações Desacopladas (60004)
-- Spec 003 Atualizada + Spec 005 (desbloqueio inicial de Sanare)

local lumusotLogin = CreatureEvent("LumusOTLogin")

function LUMUSOT.applyVocationArchetype(player, archetypeId)
	local archetype = LUMUSOT.VOCATIONS[archetypeId]
	if not archetype then
		return false
	end

	player:setStorageValue(LUMUSOT.STORAGES.VOCATION_ARCHETYPE, archetype.id)
	if player.setVocation then
		player:setVocation(Vocation(archetype.engineVocationId))
	end
	player:sendTextMessage(
		MESSAGE_EVENT_ADVANCE,
		string.format("Você adotou o arquétipo %s. %s", archetype.name, archetype.description)
	)
	player:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
	return true
end

function lumusotLogin.onLogin(player)
	-- Garante que todo jogador comece com o feitiço de cura leve Sanare desbloqueado (Spec 005)
	if player:getStorageValue(LUMUSOT.STORAGES.SPELLS.SANARE) < 1 then
		LUMUSOT.learnSpell(player, "SANARE")
	end

	local order = LUMUSOT.getOrder(player)
	local archetype = LUMUSOT.getVocationArchetype(player)

	if order then
		player:sendTextMessage(
			MESSAGE_STATUS_CONSOLE_BLUE,
			string.format("[LumusOT] %s ativa: %s", order.name, order.description)
		)
	end

	if archetype then
		player:sendTextMessage(
			MESSAGE_STATUS_CONSOLE_BLUE,
			string.format("[LumusOT] Arquétipo de combate: %s.", archetype.name)
		)
	end

	return true
end

lumusotLogin:register()
