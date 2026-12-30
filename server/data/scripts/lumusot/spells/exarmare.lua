if not LUMUSOT then
	dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua")
end

-- LumusOT — Feitiço: Exarmare (Spec 002 / 005 / 009)
-- Dano físico/energia em alvo único + interrupção/desarme curto. Bônus leve para Ordem de Solis.

local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_ENERGYDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_ENERGYHIT)
combat:setParameter(COMBAT_PARAM_DISTANCEEFFECT, CONST_ANI_ENERGY)

local disarmCondition = Condition(CONDITION_EXHAUST_COMBAT)
disarmCondition:setParameter(CONDITION_PARAM_TICKS, 1500)

function onGetFormulaValues(player, level, magicLevel)
	local min = (level / 5) + (magicLevel * 1.4) + 12
	local max = (level / 5) + (magicLevel * 2.2) + 22
	local bonus = LUMUSOT.getOrderPassiveMultiplier(player, "defense_scutum")
	return -min * bonus, -max * bonus
end

combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

local spell = Spell("instant")

function spell.onCastSpell(creature, variant)
	local player = creature:getPlayer()
	if player and not LUMUSOT.hasLearnedSpell(player, "EXARMARE") then
		player:sendCancelMessage("Você precisa aprender o feitiço Exarmare primeiro.")
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		return false
	end

	local target = Creature(variant:getNumber())
	if target and math.random(100) <= 35 then
		target:addCondition(disarmCondition)
		target:getPosition():sendMagicEffect(CONST_ME_STUN)
	end

	return combat:execute(creature, variant)
end

spell:id(2001)
spell:name("Exarmare")
spell:words("exarmare")
spell:group("attack")
spell:level(8)
spell:mana(20)
spell:range(4)
spell:needTarget(true)
spell:blockWalls(true)
spell:cooldown(2000)
spell:groupCooldown(1000)
spell:isSelfTarget(false)
spell:register()
