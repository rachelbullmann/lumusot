if not LUMUSOT then
	dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua")
end

-- LumusOT — NPC: Guarda-Portões Bram (Spec 007 / 009)
-- Guia da jornada inicial na Vila Arcana. Verifica Ordem (60001) e Varinha (60002),
-- entrega suprimentos iniciais e libera o bilhete do Expresso Astral (storage 60003).

local internalNpcName = "Guarda-Portoes Bram"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = "Guarda-Portões Bram, o guia dos recém-chegados"
npcConfig.health = 100
npcConfig.maxHealth = 100
npcConfig.walkInterval = 2000
npcConfig.walkRadius = 2
npcConfig.outfit = {
	lookType = 128,
	lookHead = 58,
	lookBody = 95,
	lookLegs = 76,
	lookFeet = 114,
	lookAddons = 0,
}
npcConfig.flags = {
	floorchange = false,
}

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
	if msg == "bilhete" or msg == "expresso" then
		if player:getStorageValue(LUMUSOT.STORAGES.ASTRAL_EXPRESS_TICKET) == 1 then
			npcHandler:say(
				"Você já tem seu bilhete do Expresso Astral! Fale com o Condutor Silas na estação para viajar à Academia de Aethelgard.",
				npc,
				creature
			)
			return true
		end

		if LUMUSOT.getOrderId(player) == 0 then
			npcHandler:say(
				"Calma lá! Você ainda precisa passar pelo Oráculo de Seleção para descobrir sua Ordem antes de embarcar.",
				npc,
				creature
			)
			return true
		end

		if player:getStorageValue(LUMUSOT.STORAGES.INTRO_QUEST) < 1 then
			npcHandler:say(
				"Não dá para ir à Academia de mãos vazias! Visite primeiro o Mestre Vaelen no Mercado das Relíquias e pegue sua varinha.",
				npc,
				creature
			)
			return true
		end

		player:setStorageValue(LUMUSOT.STORAGES.ASTRAL_EXPRESS_TICKET, 1)
		player:addItem(LUMUSOT.ITEMS.POCAO_VIDA_MENOR, 2)
		player:addItem(LUMUSOT.ITEMS.POCAO_MANA_MENOR, 2)
		player:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
		player:sendTextMessage(
			MESSAGE_EVENT_ADVANCE,
			"Bilhete do Expresso Astral liberado! Você recebeu suprimentos iniciais do Guarda-Portões Bram."
		)
		npcHandler:say(
			"Tudo certo! Liberei seu acesso ao Expresso Astral e deixei algumas poções na sua bolsa. Procure o Condutor Silas na estação!",
			npc,
			creature
		)
		return true
	end

	return true
end

npcHandler:setMessage(
	MESSAGE_GREET,
	"Olá, jovem aprendiz! Pronto para começar sua jornada em LumusOT? Diga {bilhete} quando estiver pronto para pegar o Expresso Astral."
)
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

npcType:register(npcConfig)
