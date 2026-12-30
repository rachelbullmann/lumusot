-- LumusOT — Biblioteca Central de Constantes, Storages, IDs e Helpers
-- Diretriz Spec 009: IP 100% original (zero nomes registrados de terceiros).
-- Diretriz Spec 003 Atualizada: Ordem (60001) e Vocação (60004) desacopladas.

LUMUSOT = LUMUSOT or {}

LUMUSOT.STORAGES = {
	ORDER = 60001,                 -- 1=Solis, 2=Umbra, 3=Aether, 4=Terra
	INTRO_QUEST = 60002,           -- 0=novo, 1=varinha recebida com Mestre Vaelen
	ASTRAL_EXPRESS_TICKET = 60003, -- 0=bloqueado, 1=bilhete liberado pelo Guarda-Portões Bram
	VOCATION_ARCHETYPE = 60004,    -- 1=Guardião/Duelista, 2=Arquimago/Feiticeiro, 3=Curandeiro/Herbalista, 4=Sentinel/Atirador
	PROMOTION = 60005,             -- 1=Auror, 2=Mestre em Poções (Nível 20+)

	-- Faixa reservada de feitiços desbloqueados via Grimório/Aula (60020–60039)
	SPELLS = {
		EXARMARE = 60020,
		IGNIS = 60021,
		TORPOR = 60022,
		SCUTUM = 60023,
		SANARE = 60024,
		SCINDERE = 60025,
		GLACIES = 60026,
		SALUS = 60027,
	},
}

-- Ordens (Identidade, RP, Sala Comunal e Passiva Leve ~5%)
LUMUSOT.ORDERS = {
	[1] = {
		id = 1,
		key = "solis",
		name = "Ordem de Solis",
		color = "dourado e carmesim",
		passiveType = "defense_scutum",
		passiveBonus = 0.05,
		description = "Coragem e defesa: +5% de resistência e bônus leve no feitiço Scutum.",
		effect = CONST_ME_FIREAREA,
	},
	[2] = {
		id = 2,
		key = "umbra",
		name = "Ordem de Umbra",
		color = "esmeralda e obsidiana",
		passiveType = "crit_speed",
		passiveBonus = 0.05,
		description = "Ambição e precisão: +5% de bônus ofensivo crítico leve e agilidade.",
		effect = CONST_ME_MORTAREA,
	},
	[3] = {
		id = 3,
		key = "aether",
		name = "Ordem de Aether",
		color = "safira e prata",
		passiveType = "mana_efficiency",
		passiveBonus = 0.05,
		description = "Sabedoria e poder arcano: +5% de regeneração e economia de mana.",
		effect = CONST_ME_ENERGYAREA,
	},
	[4] = {
		id = 4,
		key = "terra",
		name = "Ordem de Terra",
		color = "âmbar e musgo",
		passiveType = "healing_potions",
		passiveBonus = 0.05,
		description = "Lealdade e preservação: +5% de eficiência em curas e poções.",
		effect = CONST_ME_MAGIC_GREEN,
	},
}

-- Vocações / Arquétipos de Combate (Desacopladas da Ordem)
LUMUSOT.VOCATIONS = {
	[1] = {
		id = 1,
		key = "guardiao",
		name = "Guardião / Duelista",
		engineVocationId = 4,
		hpGain = 15,
		manaGain = 5,
		description = "Linha de frente, defesa física e impacto direto (+15 HP / +5 Mana por nível).",
	},
	[2] = {
		id = 2,
		key = "arquimago",
		name = "Arquimago / Feiticeiro",
		engineVocationId = 1,
		hpGain = 5,
		manaGain = 30,
		description = "Alto poder arcano em área e rápida evolução mágica (+5 HP / +30 Mana por nível).",
	},
	[3] = {
		id = 3,
		key = "curandeiro",
		name = "Curandeiro / Herbalista",
		engineVocationId = 2,
		hpGain = 5,
		manaGain = 30,
		description = "Especialista em cura (Sanare, Salus), controle e suporte (+5 HP / +30 Mana por nível).",
	},
	[4] = {
		id = 4,
		key = "sentinel",
		name = "Sentinel / Atirador",
		engineVocationId = 3,
		hpGain = 10,
		manaGain = 15,
		description = "Equilíbrio entre vida/mana, mobilidade e dano preciso (+10 HP / +15 Mana por nível).",
	},
}

-- Especializações Avançadas / Promotions Nível 20+ (Spec 008 — abertas a qualquer Ordem)
LUMUSOT.PROMOTIONS = {
	[1] = {
		id = 1,
		key = "auror",
		name = "Auror",
		engineVocationId = 5,
		minLevel = 20,
		description = "Caçador das Artes das Trevas: bônus contra criaturas sombrias e regeneração acelerada.",
	},
	[2] = {
		id = 2,
		key = "mestre_pocoes",
		name = "Mestre em Poções",
		engineVocationId = 6,
		minLevel = 20,
		description = "Alquimista avançado: destila poções superiores via !destilar com drops de criaturas.",
	},
}

-- Modo de compatibilidade MVP:
-- false = usa IDs nativos estáveis do Canary/OpenTibia (boot imediato sem .spr/.dat customizado)
-- true  = usa faixa customizada 50001–50099 (items_lumusot.xml + Object Builder)
LUMUSOT.USE_CUSTOM_ITEMS = false

local NATIVE_ITEMS = {
	-- Moedas (mapeadas visualmente para Cobre, Prata e Ouro)
	COIN_COBRE = 3031,       -- gold coin
	COIN_PRATA = 3035,       -- platinum coin
	COIN_OURO = 3043,        -- crystal coin

	-- Varinhas (IDs nativos Canary/OpenTibia)
	WAND_BASICA = 3074,      -- wand of vortex
	WAND_AZEVINHO = 3075,    -- wand of dragonbreath
	WAND_TEIXO = 3072,       -- wand of decay
	WAND_SALGUEIRO = 3071,   -- wand of inferno

	-- Capas e equipamentos iniciais
	CAPA_APRENDIZ = 3561,    -- jacket / tunic
	CAPA_SOLIS = 3566,       -- red robe
	CAPA_UMBRA = 3565,       -- cape
	CAPA_AETHER = 3567,      -- blue robe
	CAPA_TERRA = 3563,       -- green tunic
	BOLSA_ARCANA = 2854,     -- backpack

	-- Poções e consumíveis
	POCAO_VIDA_MENOR = 266,  -- health potion
	POCAO_MANA_MENOR = 268,  -- mana potion
	ANTIDOTO_HERBAL = 7644,  -- antidote potion
	POCAO_VIDA_MEDIA = 236,  -- strong health potion

	-- Grimórios (8 livros/spellbooks nativos distintos para Action onUse sem conflito)
	GRIMOIRE_EXARMARE = 2815,
	GRIMOIRE_IGNIS = 2816,
	GRIMOIRE_TORPOR = 2817,
	GRIMOIRE_SCUTUM = 2818,
	GRIMOIRE_SANARE = 2819,
	GRIMOIRE_SCINDERE = 2820,
	GRIMOIRE_GLACIES = 2821,
	GRIMOIRE_SALUS = 2822,

	-- Drops temáticos de criaturas (mapeados para itens nativos seguros no MVP)
	QUEIJO_MAGICO = 3607,    -- cheese
	PO_DE_RATO = 3119,       -- mouldy cheese / quest drop
	RAIZ_MANDRAGORA = 3732,  -- green mushroom / herb
	BOLSA_ERVAS = 2853,      -- bag
	ASA_DIABRETE = 5894,     -- bat wing
	FRAGMENTO_SOMBRA = 5909, -- white/dark piece of cloth
	ANEL_DE_FOCO = 3051,     -- energy ring
	TEIA_RESISTENTE = 5879,  -- spider silk
	FRASCO_VENENO = 2874,    -- vial
	CLAVA_MADEIRA = 3270,    -- club
	PELE_GROSSA = 5878,      -- minotaur leather
	ESCAMA_MAGICA = 5920,    -- green dragon scale
	PRESA_VENENOSA = 5883,   -- ape fur / fang placeholder
	MANTO_RASGADO = 5911,    -- cloth
	ESSENCIA_FRIO = 5902,    -- honeycomb / essence placeholder
	GEMA_DA_ALMA = 3028,     -- small diamond
}

local CUSTOM_ITEMS = {
	COIN_COBRE = 3031,
	COIN_PRATA = 3035,
	COIN_OURO = 3043,
	WAND_BASICA = 50001,
	WAND_AZEVINHO = 50002,
	WAND_TEIXO = 50003,
	WAND_SALGUEIRO = 50004,
	CAPA_APRENDIZ = 50010,
	CAPA_SOLIS = 50011,
	CAPA_UMBRA = 50012,
	CAPA_AETHER = 50013,
	CAPA_TERRA = 50014,
	BOLSA_ARCANA = 50015,
	POCAO_VIDA_MENOR = 50016,
	POCAO_MANA_MENOR = 50017,
	ANTIDOTO_HERBAL = 50018,
	POCAO_VIDA_MEDIA = 50019,
	GRIMOIRE_EXARMARE = 50020,
	GRIMOIRE_IGNIS = 50021,
	GRIMOIRE_TORPOR = 50022,
	GRIMOIRE_SCUTUM = 50023,
	GRIMOIRE_SANARE = 50024,
	GRIMOIRE_SCINDERE = 50025,
	GRIMOIRE_GLACIES = 50026,
	GRIMOIRE_SALUS = 50027,
	QUEIJO_MAGICO = 50030,
	PO_DE_RATO = 50031,
	RAIZ_MANDRAGORA = 50032,
	BOLSA_ERVAS = 50033,
	ASA_DIABRETE = 50034,
	FRAGMENTO_SOMBRA = 50035,
	ANEL_DE_FOCO = 50036,
	TEIA_RESISTENTE = 50037,
	FRASCO_VENENO = 50038,
	CLAVA_MADEIRA = 50039,
	PELE_GROSSA = 50040,
	ESCAMA_MAGICA = 50041,
	PRESA_VENENOSA = 50042,
	MANTO_RASGADO = 50043,
	ESSENCIA_FRIO = 50044,
	GEMA_DA_ALMA = 50045,
}

LUMUSOT.ITEMS = LUMUSOT.USE_CUSTOM_ITEMS and CUSTOM_ITEMS or NATIVE_ITEMS

-- Coordenadas iniciais no mapa padrão do Canary (Thais/Temple fallback para boot rápido).
-- Atualizar quando a ala customizada da Academia de Aethelgard for anexada no RME.
LUMUSOT.POSITIONS = {
	SALAO_SELECAO = Position(32369, 32241, 7),
	VILA_ARCANA_ESTACAO = Position(32369, 32241, 7),
	ACADEMIA_AETHELGARD_ESTACAO = Position(32360, 32230, 7),
	SALA_COMUNAL_SOLIS = Position(32365, 32235, 7),
	SALA_COMUNAL_UMBRA = Position(32373, 32235, 7),
	SALA_COMUNAL_AETHER = Position(32365, 32245, 7),
	SALA_COMUNAL_TERRA = Position(32373, 32245, 7),
}

-- Metadados dos 8 feitiços iniciais (Latim — Spec 002 / 005 / 009)
LUMUSOT.SPELLS_META = {
	EXARMARE = {
		name = "Exarmare",
		words = "exarmare",
		storage = LUMUSOT.STORAGES.SPELLS.EXARMARE,
		grimoireId = LUMUSOT.ITEMS.GRIMOIRE_EXARMARE,
		level = 8,
		mana = 20,
		cooldown = 2000,
	},
	IGNIS = {
		name = "Ignis",
		words = "ignis",
		storage = LUMUSOT.STORAGES.SPELLS.IGNIS,
		grimoireId = LUMUSOT.ITEMS.GRIMOIRE_IGNIS,
		level = 10,
		mana = 30,
		cooldown = 3000,
	},
	TORPOR = {
		name = "Torpor",
		words = "torpor",
		storage = LUMUSOT.STORAGES.SPELLS.TORPOR,
		grimoireId = LUMUSOT.ITEMS.GRIMOIRE_TORPOR,
		level = 12,
		mana = 35,
		cooldown = 4000,
	},
	SCUTUM = {
		name = "Scutum",
		words = "scutum",
		storage = LUMUSOT.STORAGES.SPELLS.SCUTUM,
		grimoireId = LUMUSOT.ITEMS.GRIMOIRE_SCUTUM,
		level = 12,
		mana = 40,
		cooldown = 8000,
	},
	SANARE = {
		name = "Sanare",
		words = "sanare",
		storage = LUMUSOT.STORAGES.SPELLS.SANARE,
		grimoireId = LUMUSOT.ITEMS.GRIMOIRE_SANARE,
		level = 1,
		mana = 25,
		cooldown = 2000,
		starter = true,
	},
	SCINDERE = {
		name = "Scindere",
		words = "scindere",
		storage = LUMUSOT.STORAGES.SPELLS.SCINDERE,
		grimoireId = LUMUSOT.ITEMS.GRIMOIRE_SCINDERE,
		level = 15,
		mana = 45,
		cooldown = 4000,
	},
	GLACIES = {
		name = "Glacies",
		words = "glacies",
		storage = LUMUSOT.STORAGES.SPELLS.GLACIES,
		grimoireId = LUMUSOT.ITEMS.GRIMOIRE_GLACIES,
		level = 16,
		mana = 50,
		cooldown = 6000,
	},
	SALUS = {
		name = "Salus",
		words = "salus",
		storage = LUMUSOT.STORAGES.SPELLS.SALUS,
		grimoireId = LUMUSOT.ITEMS.GRIMOIRE_SALUS,
		level = 18,
		mana = 60,
		cooldown = 6000,
	},
}

function LUMUSOT.getOrderId(player)
	local value = player:getStorageValue(LUMUSOT.STORAGES.ORDER)
	if value < 1 or value > 4 then
		return 0
	end
	return value
end

function LUMUSOT.getOrder(player)
	local id = LUMUSOT.getOrderId(player)
	return LUMUSOT.ORDERS[id]
end

function LUMUSOT.getVocationArchetypeId(player)
	local value = player:getStorageValue(LUMUSOT.STORAGES.VOCATION_ARCHETYPE)
	if value < 1 or value > 4 then
		return 0
	end
	return value
end

function LUMUSOT.getVocationArchetype(player)
	local id = LUMUSOT.getVocationArchetypeId(player)
	return LUMUSOT.VOCATIONS[id]
end

function LUMUSOT.getOrderPassiveMultiplier(player, passiveType)
	local order = LUMUSOT.getOrder(player)
	if order and order.passiveType == passiveType then
		return 1.0 + order.passiveBonus
	end
	return 1.0
end

function LUMUSOT.hasLearnedSpell(player, spellKey)
	local meta = LUMUSOT.SPELLS_META[spellKey]
	if not meta then
		return false
	end
	if meta.starter then
		return true
	end
	return player:getStorageValue(meta.storage) == 1
end

function LUMUSOT.learnSpell(player, spellKey)
	local meta = LUMUSOT.SPELLS_META[spellKey]
	if not meta then
		return false
	end
	player:setStorageValue(meta.storage, 1)
	if player.learnSpell then
		player:learnSpell(meta.name)
	end
	return true
end
