if not LUMUSOT then
	dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua")
end

-- LumusOT — Feitiço: Ignis (Spec 002 / 005 / 009)
-- Dano de fogo em cone curto + queimadura leve por tempo.

local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_FIREDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_FIREAREA)
combat:setArea(createCombatArea(AREA_SHORTWAVE3))

local burnCondition = Condition(CONDITION_FIRE)
burnCondition:setParameter(CONDITION_PARAM_DELAYED, true)
burnCondition:addDamage(3, 2000, -10)
combat:addCondition(burnCondition)

function onGetFormulaValues(player, level, magicLevel)
	local min = (level / 5) + (magicLevel * 1.6) + 15
	local max = (level / 5) + (magicLevel * 2.6) + 28
	local bonus = LUMUSOT.getOrderPassiveMultiplier(player, "crit_speed")
	return -min * bonus, -max * bonus
end

combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

local spell = Spell("instant")

function spell.onCastSpell(creature, variant)
	local player = creature:getPlayer()
	if player and not LUMUSOT.hasLearnedSpell(player, "IGNIS") then
		player:sendCancelMessage("Você precisa aprender o feitiço Ignis primeiro.")
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		return false
	end

	return combat:execute(creature, variant)
end

spell:id(2002)
spell:name("Ignis")
spell:words("ignis")
spell:group("attack")
spell:level(10)
spell:mana(30)
spell:needDirection(true)
spell:cooldown(3000)
spell:groupCooldown(1500)
spell:register()
