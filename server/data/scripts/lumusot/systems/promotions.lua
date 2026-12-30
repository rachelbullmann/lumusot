if not LUMUSOT then
	dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua")
end

-- LumusOT — Sistema de Especializações / Promotions Nível 20+ (Spec 008 / 009)
-- Storage 60005: 1 = Auror, 2 = Mestre em Poções (aberta a qualquer Ordem).

local DARK_CREATURES = {
	["bicho-papao"] = true,
	["dementador menor"] = true,
	["serpente das sombras"] = true,
}

function LUMUSOT.getPromotionId(player)
	local value = player:getStorageValue(LUMUSOT.STORAGES.PROMOTION)
	if value < 1 or value > 2 then
		return 0
	end
	return value
end

function LUMUSOT.getPromotion(player)
	local id = LUMUSOT.getPromotionId(player)
	return LUMUSOT.PROMOTIONS[id]
end

function LUMUSOT.applyPromotion(player, promotionId)
	local promo = LUMUSOT.PROMOTIONS[promotionId]
	if not promo then
		return false
	end

	player:setStorageValue(LUMUSOT.STORAGES.PROMOTION, promo.id)
	if player.setVocation then
		player:setVocation(Vocation(promo.engineVocationId))
	end
	player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_YELLOW)
	player:sendTextMessage(
		MESSAGE_EVENT_ADVANCE,
		string.format("Parabéns! Você foi promovido a %s. %s", promo.name, promo.description)
	)
	return true
end

function LUMUSOT.getAurorDarkBonus(player, target)
	if not player or not target then
		return 1.0
	end
	if LUMUSOT.getPromotionId(player) ~= 1 then
		return 1.0
	end
	local targetName = target:getName():lower()
	if DARK_CREATURES[targetName] then
		return 1.15
	end
	return 1.0
end

-- TalkAction de Alquimia para Mestre em Poções: !destilar vida | !destilar mana | !destilar antidoto
local ALCHEMY_RECIPES = {
	vida = {
		ingredientId = LUMUSOT.ITEMS.RAIZ_MANDRAGORA,
		ingredientName = "Raiz de Mandrágora",
		resultId = LUMUSOT.ITEMS.POCAO_VIDA_MEDIA,
		resultName = "Poção de Vida Média",
		resultCount = 2,
	},
	mana = {
		ingredientId = LUMUSOT.ITEMS.ASA_DIABRETE,
		ingredientName = "Asa de Diabrete",
		resultId = LUMUSOT.ITEMS.POCAO_MANA_MENOR,
		resultName = "Poção de Mana Menor",
		resultCount = 3,
	},
	antidoto = {
		ingredientId = LUMUSOT.ITEMS.PRESA_VENENOSA,
		ingredientName = "Presa Venenosa",
		resultId = LUMUSOT.ITEMS.ANTIDOTO_HERBAL,
		resultName = "Antídoto Herbal",
		resultCount = 3,
	},
}

local distillTalk = TalkAction("!destilar")

function distillTalk.onSay(player, words, param)
	if LUMUSOT.getPromotionId(player) ~= 2 then
		player:sendCancelMessage("Apenas um Mestre em Poções (Nível 20+) pode usar alquimia avançada.")
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		return false
	end

	local key = param:lower():gsub("^%s*(.-)%s*$", "%1")
	local recipe = ALCHEMY_RECIPES[key]
	if not recipe then
		player:sendTextMessage(
			MESSAGE_STATUS_CONSOLE_BLUE,
			"Receitas disponíveis: !destilar vida (Raiz de Mandrágora), !destilar mana (Asa de Diabrete), !destilar antidoto (Presa Venenosa)."
		)
		return false
	end

	if player:getItemCount(recipe.ingredientId) < 1 then
		player:sendCancelMessage(string.format("Você precisa de 1x %s para destilar esta receita.", recipe.ingredientName))
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		return false
	end

	player:removeItem(recipe.ingredientId, 1)
	player:addItem(recipe.resultId, recipe.resultCount)
	player:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
	player:sendTextMessage(
		MESSAGE_EVENT_ADVANCE,
		string.format("Alquimia concluída! Você destilou %dx %s.", recipe.resultCount, recipe.resultName)
	)
	return false
end

distillTalk:separator(" ")
distillTalk:groupType("normal")
distillTalk:register()
