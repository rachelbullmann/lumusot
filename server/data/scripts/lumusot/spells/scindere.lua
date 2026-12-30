if not LUMUSOT then
	dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua")
end

-- LumusOT — Feitiço: Scindere (Spec 002 / 005 / 009)
-- Dano físico cortante em alvo único + sangramento por tempo.

local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_PHYSICALDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_DRAWBLOOD)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_SMALLSTONE)

local bleedCondition = Condition(CONDITION_BLEEDING)
bleedCondition:setParameter(CONDITION_PARAM_DELAYED, true)
bleedCondition:addDamage(4, 2000, -14)
combat:addCondition(bleedCondition)

function onGetFormulaValues(player, level, magicLevel)
	local min = (level / 5) + (magicLevel * 2.0) + 24
	local max = (level / 5) + (magicLevel * 3.0) + 40
	local bonus = LUMUSOT.getOrderPassiveMultiplier(player, "crit_speed")
	return -min * bonus, -max * bonus
end

combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

local spell = Spell("instant")

function spell.onCastSpell(creature, variant)
	local player = creature:getPlayer()
	if player and not LUMUSOT.hasLearnedSpell(player, "SCINDERE") then
		player:sendCancelMessage("Você precisa aprender o feitiço Scindere primeiro.")
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		return false
	end

	return combat:execute(creature, variant)
end

spell:id(2006)
spell:name("Scindere")
spell:words("scindere")
spell:group("attack")
spell:level(15)
spell:mana(45)
spell:range(4)
spell:needTarget(true)
spell:blockWalls(true)
spell:cooldown(4000)
spell:groupCooldown(1500)
spell:register()
