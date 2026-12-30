if not LUMUSOT then
	dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua")
end

-- LumusOT — NPC: Alfaiate Clara (Spec 007 / 009)
-- Loja de capas, uniformes e bolsas no Mercado das Relíquias (Vila Arcana).

local internalNpcName = "Alfaiate Clara"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = "Alfaiate Clara, costureira de mantos e uniformes da Vila Arcana"
npcConfig.health = 100
npcConfig.maxHealth = 100
npcConfig.walkInterval = 2000
npcConfig.walkRadius = 2
npcConfig.outfit = {
	lookType = 138,
	lookHead = 95,
	lookBody = 77,
	lookLegs = 86,
	lookFeet = 114,
	lookAddons = 1,
}
npcConfig.flags = {
	floorchange = false,
}

npcConfig.shop = {
	{ itemName = "capa de aprendiz", clientId = LUMUSOT.ITEMS.CAPA_APRENDIZ, buy = 60 },
	{ itemName = "bolsa arcana", clientId = LUMUSOT.ITEMS.BOLSA_ARCANA, buy = 40 },
}

local ORDER_CLOAKS = {
	[1] = LUMUSOT.ITEMS.CAPA_SOLIS,
	[2] = LUMUSOT.ITEMS.CAPA_UMBRA,
	[3] = LUMUSOT.ITEMS.CAPA_AETHER,
	[4] = LUMUSOT.ITEMS.CAPA_TERRA,
}

local CLOAK_COST = 120

local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)

npcType.onThink = function(npc, interval)
	npcHandler:onThink(npc, interval)
end

npcType.onAppear = function(npc, creature)
	npcHandler:onAppear(npc, creature)
end

npcType.onDisappear = function(npc, creature)
	npcHandler:onDisappear(npc, creature)
end

npcType.onMove = function(npc, creature, fromPosition, toPosition)
	npcHandler:onMove(npc, creature, fromPosition, toPosition)
end

npcType.onSay = function(npc, creature, type, message)
	npcHandler:onSay(npc, creature, type, message)
end

npcType.onCloseChannel = function(npc, creature)
	npcHandler:onCloseChannel(npc, creature)
end

local function creatureSayCallback(npc, creature, type, message)
	local player = Player(creature)
	if not player or not npcHandler:checkInteraction(npc, creature) then
		return false
	end

	local msg = message:lower()
	if msg == "capa" then
		local order = LUMUSOT.getOrder(player)
		if not order then
			npcHandler:say(
				"Você ainda não pertence a nenhuma Ordem! Visite o Oráculo de Seleção primeiro.",
				npc,
				creature
			)
			return true
		end

		local cloakId = ORDER_CLOAKS[order.id]
		if player:removeMoney(CLOAK_COST) then
			player:addItem(cloakId, 1)
			player:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
			npcHandler:say(
				string.format("Aqui está sua capa sob medida da %s (%s)!", order.name, order.color),
				npc,
				creature
			)
		else
			npcHandler:say(
				string.format(
					"Uma capa personalizada da %s custa %d moedas de cobre.",
					order.name,
					CLOAK_COST
				),
				npc,
				creature
			)
		end
		return true
	end

	return true
end

npcHandler:setMessage(
	MESSAGE_GREET,
	"Mantos para todas as ocasiões, |PLAYERNAME|! Diga {trade} para ver nossos equipamentos ou {capa} para encomendar o uniforme da sua Ordem."
)
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

npcType:register(npcConfig)
