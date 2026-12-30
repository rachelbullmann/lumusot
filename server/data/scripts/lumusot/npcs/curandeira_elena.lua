if not LUMUSOT then
	dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua")
end

-- LumusOT — NPC: Curandeira Elena (Spec 007 / 009)
-- Ala Médica da Academia de Aethelgard. Restaura 100% do HP, remove veneno/queimadura
-- (grátis até nível 10; pequena taxa após) e vende poções básicas.

local internalNpcName = "Curandeira Elena"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = "Curandeira Elena, responsável pela Ala Médica de Aethelgard"
npcConfig.health = 100
npcConfig.maxHealth = 100
npcConfig.walkInterval = 2000
npcConfig.walkRadius = 2
npcConfig.outfit = {
	lookType = 140,
	lookHead = 0,
	lookBody = 0,
	lookLegs = 85,
	lookFeet = 114,
	lookAddons = 0,
}
npcConfig.flags = {
	floorchange = false,
}

npcConfig.shop = {
	{ itemName = "pocao de vida menor", clientId = LUMUSOT.ITEMS.POCAO_VIDA_MENOR, buy = 35 },
	{ itemName = "pocao de mana menor", clientId = LUMUSOT.ITEMS.POCAO_MANA_MENOR, buy = 40 },
	{ itemName = "antidoto herbal", clientId = LUMUSOT.ITEMS.ANTIDOTO_HERBAL, buy = 30 },
	{ itemName = "pocao de vida media", clientId = LUMUSOT.ITEMS.POCAO_VIDA_MEDIA, buy = 110 },
}

local HEAL_COST_AFTER_LVL10 = 25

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
	if msg == "curar" or msg == "heal" then
		local needsCost = player:getLevel() > 10
		if needsCost and not player:removeMoney(HEAL_COST_AFTER_LVL10) then
			npcHandler:say(
				string.format("Acima do nível 10 o tratamento custa %d moedas de cobre para repor as ervas.", HEAL_COST_AFTER_LVL10),
				npc,
				creature
			)
			return true
		end

		local missingHp = player:getMaxHealth() - player:getHealth()
		if missingHp > 0 then
			player:addHealth(missingHp)
		end
		player:removeCondition(CONDITION_POISON)
		player:removeCondition(CONDITION_FIRE)
		player:removeCondition(CONDITION_BLEEDING)
		player:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
		npcHandler:say("Pronto! Seus ferimentos e toxinas foram tratados. Tenha mais cuidado pelos corredores!", npc, creature)
		return true
	end

	return true
end

npcHandler:setMessage(
	MESSAGE_GREET,
	"Cuidado pelos corredores de Aethelgard, |PLAYERNAME|! Se estiver ferido, diga {curar}. Se precisar de poções, diga {trade}."
)
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

npcType:register(npcConfig)
