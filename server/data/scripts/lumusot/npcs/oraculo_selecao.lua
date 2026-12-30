if not LUMUSOT then
	dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua")
end

-- LumusOT — NPC: Oráculo de Seleção (Spec 001 / 003 Atualizada / 009)
-- Define a Ordem do jogador em storage 60001 (1=Solis, 2=Umbra, 3=Aether, 4=Terra).
-- Impede troca após a primeira seleção.

local internalNpcName = "Oraculo de Selecao"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = "o Oráculo de Seleção da Academia de Aethelgard"
npcConfig.health = 100
npcConfig.maxHealth = 100
npcConfig.walkInterval = 0
npcConfig.walkRadius = 0
npcConfig.outfit = {
	lookType = 130,
	lookHead = 95,
	lookBody = 114,
	lookLegs = 114,
	lookFeet = 79,
	lookAddons = 3,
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

local ORDER_KEYWORDS = {
	solis = 1,
	umbra = 2,
	aether = 3,
	terra = 4,
}

local function greetCallback(npc, creature)
	local player = Player(creature)
	if not player then
		return false
	end

	local order = LUMUSOT.getOrder(player)
	if order then
		npcHandler:setMessage(
			MESSAGE_GREET,
			string.format(
				"Saudações, |PLAYERNAME|. Seu destino já está selado na %s (%s). Honre seu juramento!",
				order.name,
				order.color
			)
		)
	else
		npcHandler:setMessage(
			MESSAGE_GREET,
			"Bem-vindo ao Salão de Seleção, |PLAYERNAME|. Qual Ordem chama por você: {solis}, {umbra}, {aether} ou {terra}? Lembre-se: sua Ordem define sua identidade e passiva leve, sem limitar seu estilo de combate."
		)
	end
	return true
end

local function creatureSayCallback(npc, creature, type, message)
	local player = Player(creature)
	if not player or not npcHandler:checkInteraction(npc, creature) then
		return false
	end

	local msg = message:lower()
	local currentOrder = LUMUSOT.getOrder(player)
	if currentOrder then
		npcHandler:say(
			string.format("Você já pertence à %s e não pode alterar sua Ordem por aqui.", currentOrder.name),
			npc,
			creature
		)
		return true
	end

	local chosenId = ORDER_KEYWORDS[msg]
	if chosenId then
		local order = LUMUSOT.ORDERS[chosenId]
		npcHandler:setTopic(player:getId(), chosenId)
		npcHandler:say(
			string.format("%s — %s Deseja confirmar sua entrada na %s? Diga {sim} ou escolha outra Ordem.", order.name, order.description, order.name),
			npc,
			creature
		)
		return true
	end

	local topic = npcHandler:getTopic(player:getId())
	if msg == "sim" and topic >= 1 and topic <= 4 then
		local order = LUMUSOT.ORDERS[topic]
		player:setStorageValue(LUMUSOT.STORAGES.ORDER, order.id)
		player:getPosition():sendMagicEffect(order.effect)
		player:sendTextMessage(
			MESSAGE_EVENT_ADVANCE,
			string.format("Você foi escolhido pela %s! %s", order.name, order.description)
		)
		npcHandler:say(
			string.format(
				"Assim está selado! Bem-vindo à %s. Agora visite Mestre Vaelen na Vila Arcana para escolher seu arquétipo de combate e receber sua primeira varinha.",
				order.name
			),
			npc,
			creature
		)
		npcHandler:setTopic(player:getId(), 0)
		return true
	end

	return true
end

npcHandler:setCallback(CALLBACK_GREET, greetCallback)
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

npcType:register(npcConfig)
