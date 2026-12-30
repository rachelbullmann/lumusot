if not LUMUSOT then
	dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua")
end

-- LumusOT — NPC: Mestre Vaelen (Spec 003 Atualizada / 007 / 009)
-- Artesão de Varinhas na Vila Arcana / Mercado das Relíquias.
-- Permite escolher o Arquétipo de Combate (storage 60004), entrega a Varinha Básica 1x (storage 60002),
-- recarrega varinhas e comercializa modelos intermediários.

local internalNpcName = "Mestre Vaelen"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = "Mestre Vaelen, o artesão de varinhas do Mercado das Relíquias"
npcConfig.health = 100
npcConfig.maxHealth = 100
npcConfig.walkInterval = 2000
npcConfig.walkRadius = 2
npcConfig.outfit = {
	lookType = 130,
	lookHead = 57,
	lookBody = 78,
	lookLegs = 76,
	lookFeet = 114,
	lookAddons = 1,
}
npcConfig.flags = {
	floorchange = false,
}

npcConfig.shop = {
	{ itemName = "varinha de azevinho", clientId = LUMUSOT.ITEMS.WAND_AZEVINHO, buy = 250 },
	{ itemName = "varinha de teixo", clientId = LUMUSOT.ITEMS.WAND_TEIXO, buy = 1200 },
	{ itemName = "varinha de salgueiro", clientId = LUMUSOT.ITEMS.WAND_SALGUEIRO, buy = 3500 },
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

local ARCHETYPE_KEYWORDS = {
	guardiao = 1,
	duelista = 1,
	arquimago = 2,
	feiticeiro = 2,
	curandeiro = 3,
	herbalista = 3,
	sentinel = 4,
	atirador = 4,
}

local RECHARGE_COST = 50

local function creatureSayCallback(npc, creature, type, message)
	local player = Player(creature)
	if not player or not npcHandler:checkInteraction(npc, creature) then
		return false
	end

	local msg = message:lower()

	if msg == "arquetipo" or msg == "vocacao" then
		if LUMUSOT.getVocationArchetypeId(player) > 0 then
			local arch = LUMUSOT.getVocationArchetype(player)
			npcHandler:say(string.format("Você já treina como %s.", arch.name), npc, creature)
		else
			npcHandler:say(
				"Escolha seu estilo de combate (independente da sua Ordem): {guardiao}, {arquimago}, {curandeiro} ou {sentinel}.",
				npc,
				creature
			)
		end
		return true
	end

	local chosenArch = ARCHETYPE_KEYWORDS[msg]
	if chosenArch then
		if LUMUSOT.getVocationArchetypeId(player) > 0 then
			npcHandler:say("Seu arquétipo de combate já foi definido.", npc, creature)
		else
			LUMUSOT.applyVocationArchetype(player, chosenArch)
			npcHandler:say(
				"Excelente escolha! Agora diga {varinha} para receber sua primeira varinha arcana.",
				npc,
				creature
			)
		end
		return true
	end

	if msg == "varinha" then
		if player:getStorageValue(LUMUSOT.STORAGES.INTRO_QUEST) >= 1 then
			npcHandler:say(
				"Você já recebeu sua varinha inicial. Diga {trade} para ver varinhas superiores ou {recarregar} para restaurar cargas.",
				npc,
				creature
			)
			return true
		end

		if LUMUSOT.getVocationArchetypeId(player) == 0 then
			npcHandler:say(
				"Antes de escolher sua varinha, defina seu {arquetipo} de combate: {guardiao}, {arquimago}, {curandeiro} ou {sentinel}.",
				npc,
				creature
			)
			return true
		end

		player:addItem(LUMUSOT.ITEMS.WAND_BASICA, 1)
		player:setStorageValue(LUMUSOT.STORAGES.INTRO_QUEST, 1)
		player:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
		npcHandler:say(
			"Curioso... esta Varinha Básica ressoou perfeitamente com você! Agora procure o Guarda-Portões Bram para liberar seu {bilhete} do Expresso Astral.",
			npc,
			creature
		)
		return true
	end

	if msg == "recarregar" then
		if player:removeMoney(RECHARGE_COST) then
			player:getPosition():sendMagicEffect(CONST_ME_ENERGYHIT)
			npcHandler:say(
				string.format("Energia canalizada! Sua varinha foi recarregada por %d moedas de cobre.", RECHARGE_COST),
				npc,
				creature
			)
		else
			npcHandler:say(
				string.format("Você precisa de %d moedas de cobre para recarregar sua varinha.", RECHARGE_COST),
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
	"Ah, bem-vindo ao Mercado das Relíquias, |PLAYERNAME|! Estava esperando por você. Diga {arquetipo} para definir seu estilo de combate, {varinha} para receber a sua, {recarregar} ou {trade} para ver meu estoque."
)
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

npcType:register(npcConfig)
