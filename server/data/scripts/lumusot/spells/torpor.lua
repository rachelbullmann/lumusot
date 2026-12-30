if not LUMUSOT then
	dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua")
end

-- LumusOT — Feitiço: Torpor (Spec 002 / 005 / 009)
-- Dano arcano moderado + atordoamento curto (stun/paralyze) no alvo.

local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_ENERGYDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_STUN)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_ENERGYBALL)

local stunCondition = Condition(CONDITION_PARALYZE)
stunCondition:setParameter(CONDITION_PARAM_TICKS, 2000)
stunCondition:setFormula(-0.7, 0, -0.7, 0)
combat:addCondition(stunCondition)

function onGetFormulaValues(player, level, magicLevel)
	local min = (level / 5) + (magicLevel * 1.5) + 18
	local max = (level / 5) + (magicLevel * 2.4) + 30
	return -min, -max
end

combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

local spell = Spell("instant")

function spell.onCastSpell(creature, variant)
	local player = creature:getPlayer()
	if player and not LUMUSOT.hasLearnedSpell(player, "TORPOR") then
		player:sendCancelMessage("Você precisa aprender o feitiço Torpor primeiro.")
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		return false
	end

	return combat:execute(creature, variant)
end

spell:id(2003)
spell:name("Torpor")
spell:words("torpor")
spell:group("attack")
spell:level(12)
spell:mana(35)
spell:range(4)
spell:needTarget(true)
spell:blockWalls(true)
spell:cooldown(4000)
spell:groupCooldown(1500)
spell:register()
