if not LUMUSOT then
	dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua")
end

-- LumusOT — Sincronização Servidor → OTClient via ExtendedOpcode 201
-- Envia Ordem (60001), Arquétipo (60004), Promotion (60005) e Feitiços aprendidos (60020–60027).

LUMUSOT.OPCODE_CLIENT_SYNC = 201

function LUMUSOT.syncClient(player)
	if not player or not player.sendExtendedOpcode then
		return false
	end

	local order = LUMUSOT.getOrder(player)
	local vocation = LUMUSOT.getVocationArchetype(player)
	local promo = LUMUSOT.getPromotion and LUMUSOT.getPromotion(player) or nil

	local spellsParts = {}
	for key, _ in pairs(LUMUSOT.SPELLS_META) do
		local learned = LUMUSOT.hasLearnedSpell(player, key) and "true" or "false"
		table.insert(spellsParts, string.format('"%s":%s', key, learned))
	end

	local payload = string.format(
		'{"orderName":"%s","vocationName":"%s","promotionName":"%s","spells":{%s}}',
		order and order.name or "Nenhuma (Oráculo de Seleção)",
		vocation and vocation.name or "Aprendiz (Mestre Vaelen)",
		promo and promo.name or "Nenhuma (Nível 20+)",
		table.concat(spellsParts, ",")
	)

	player:sendExtendedOpcode(LUMUSOT.OPCODE_CLIENT_SYNC, payload)
	return true
end

local clientSyncLogin = CreatureEvent("LumusOTClientSyncLogin")

function clientSyncLogin.onLogin(player)
	addEvent(function(playerId)
		local p = Player(playerId)
		if p then
			LUMUSOT.syncClient(p)
		end
	end, 500, player:getId())
	return true
end

clientSyncLogin:register()
