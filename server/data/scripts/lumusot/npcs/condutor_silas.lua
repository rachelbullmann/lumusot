if not LUMUSOT then
	dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua")
end

-- LumusOT — NPC: Condutor Silas (Spec 004 / 007 / 009)
-- Responsável pelo Expresso Astral: transporte bidirecional entre
-- Vila Arcana e Academia de Aethelgard (exige storage 60003 == 1).

local internalNpcName = "Condutor Silas"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = "Condutor Silas do Expresso Astral"
npcConfig.health = 100
npcConfig.maxHealth = 100
npcConfig.walkInterval = 1500
npcConfig.walkRadius = 1
npcConfig.outfit = {
	lookType = 132,
	lookHead = 114,
	lookBody = 88,
	lookLegs = 114,
	lookFeet = 114,
	lookAddons = 1,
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

	if msg == "viajar" or msg == "academia" or msg == "aethelgard" then
		if player:getStorageValue(LUMUSOT.STORAGES.ASTRAL_EXPRESS_TICKET) ~= 1 then
			npcHandler:say(
				"Você ainda não possui autorização para embarcar no Expresso Astral. Fale primeiro com o Guarda-Portões Bram!",
				npc,
				creature
			)
			return true
		end

		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		player:teleportTo(LUMUSOT.POSITIONS.ACADEMIA_AETHELGARD_ESTACAO)
		LUMUSOT.POSITIONS.ACADEMIA_AETHELGARD_ESTACAO:sendMagicEffect(CONST_ME_TELEPORT)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Bem-vindo à estação da Academia de Aethelgard!")
		npcHandler:releaseFocus(creature)
		return true
	end

	if msg == "vila" or msg == "retornar" or msg == "mercado" then
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		player:teleportTo(LUMUSOT.POSITIONS.VILA_ARCANA_ESTACAO)
		LUMUSOT.POSITIONS.VILA_ARCANA_ESTACAO:sendMagicEffect(CONST_ME_TELEPORT)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Você retornou à estação da Vila Arcana.")
		npcHandler:releaseFocus(creature)
		return true
	end

	return true
end

npcHandler:setMessage(
	MESSAGE_GREET,
	"Todos a bordo do Expresso Astral, |PLAYERNAME|! Deseja embarcar para a {academia} de Aethelgard ou retornar à {vila} Arcana?"
)
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

npcType:register(npcConfig)
