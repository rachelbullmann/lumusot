if not LUMUSOT then
	dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua")
end

-- LumusOT — Feitiço: Sanare (Spec 002 / 005 / 009)
-- Cura própria inicial (desbloqueada para todos os jogadores desde o nível 1). Bônus leve para Ordem de Terra.

local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HEALING)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_MAGIC_BLUE)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)

function onGetFormulaValues(player, level, magicLevel)
	local min = (level / 5) + (magicLevel * 1.4) + 18
	local max = (level / 5) + (magicLevel * 1.9) + 30
	local bonus = LUMUSOT.getOrderPassiveMultiplier(player, "healing_potions")
	return min * bonus, max * bonus
end

combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

local spell = Spell("instant")

function spell.onCastSpell(creature, variant)
	return combat:execute(creature, variant)
end

spell:id(2005)
spell:name("Sanare")
spell:words("sanare")
spell:group("healing")
spell:level(1)
spell:mana(25)
spell:isSelfTarget(true)
spell:cooldown(2000)
spell:groupCooldown(1000)
spell:register()
