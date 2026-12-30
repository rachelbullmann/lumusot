if not LUMUSOT then
	dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua")
end

-- LumusOT — NPC: Arquimestre Doran (Spec 008 / 009)
-- Responsável pela Avaliação de Especialização / Promotion no Nível 20+ (storage 60005).
-- Aberto a qualquer Ordem: Auror (1) ou Mestre em Poções (2).

local internalNpcName = "Arquimestre Doran"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = "Arquimestre Doran, examinador das especializações avançadas de Aethelgard"
npcConfig.health = 100
npcConfig.maxHealth = 100
npcConfig.walkInterval = 1500
npcConfig.walkRadius = 2
npcConfig.outfit = {
	lookType = 130,
	lookHead = 0,
	lookBody = 94,
	lookLegs = 114,
	lookFeet = 79,
	lookAddons = 3,
}
npcConfig.flags = {
	floorchange = false,
}

local PROMOTION_MIN_LEVEL = 20
local PROMOTION_FEE = 1000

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
	local currentPromo = LUMUSOT.getPromotion(player)
	if currentPromo then
		npcHandler:say(
			string.format("Você já conquistou o título de %s. Continue honrando a Academia de Aethelgard!", currentPromo.name),
			npc,
			creature
		)
		return true
	end

	if msg == "especializacao" or msg == "promotion" then
		if player:getLevel() < PROMOTION_MIN_LEVEL then
			npcHandler:say(
				string.format("Volte quando atingir o nível %d para realizar sua avaliação de especialização.", PROMOTION_MIN_LEVEL),
				npc,
				creature
			)
			return true
		end

		if LUMUSOT.getOrderId(player) == 0 or LUMUSOT.getVocationArchetypeId(player) == 0 then
			npcHandler:say(
				"Você precisa ter uma Ordem (Oráculo de Seleção) e um Arquétipo de combate (Mestre Vaelen) antes da promoção.",
				npc,
				creature
			)
			return true
		end

		npcHandler:say(
			string.format(
				"Qualquer Ordem pode escolher entre {auror} (combate contra trevas) ou {pocoes} (Mestre em Poções, alquimia avançada). A taxa de registro é %d moedas de cobre.",
				PROMOTION_FEE
			),
			npc,
			creature
		)
		return true
	end

	if msg == "auror" then
		npcHandler:setTopic(player:getId(), 1)
		npcHandler:say(
			string.format("Deseja se tornar um Auror por %d moedas de cobre? Diga {sim} para confirmar.", PROMOTION_FEE),
			npc,
			creature
		)
		return true
	end

	if msg == "pocoes" or msg == "mestre em pocoes" or msg == "alquimia" then
		npcHandler:setTopic(player:getId(), 2)
		npcHandler:say(
			string.format("Deseja se tornar um Mestre em Poções por %d moedas de cobre? Diga {sim} para confirmar.", PROMOTION_FEE),
			npc,
			creature
		)
		return true
	end

	local topic = npcHandler:getTopic(player:getId())
	if msg == "sim" and (topic == 1 or topic == 2) then
		if player:getLevel() < PROMOTION_MIN_LEVEL then
			npcHandler:say(string.format("Você precisa ser nível %d ou superior.", PROMOTION_MIN_LEVEL), npc, creature)
			npcHandler:setTopic(player:getId(), 0)
			return true
		end

		if not player:removeMoney(PROMOTION_FEE) then
			npcHandler:say(string.format("Você precisa de %d moedas de cobre para concluir o registro.", PROMOTION_FEE), npc, creature)
			npcHandler:setTopic(player:getId(), 0)
			return true
		end

		LUMUSOT.applyPromotion(player, topic)
		npcHandler:say("Excelente! Seu novo título foi registrado nos anais da Academia de Aethelgard.", npc, creature)
		npcHandler:setTopic(player:getId(), 0)
		return true
	end

	return true
end

npcHandler:setMessage(
	MESSAGE_GREET,
	"Saudações, |PLAYERNAME|. Sou Arquimestre Doran. A partir do nível 20, diga {especializacao} para escolher entre {auror} ou Mestre em {pocoes}."
)
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

npcType:register(npcConfig)
