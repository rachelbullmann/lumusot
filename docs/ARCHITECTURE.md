# ARCHITECTURE.md - Tibia Potter

## 1. Stack e Engine
- **Servidor:** Canary (OpenTibiaBR) ou The Forgotten Server (TFS 1.4+) — preferência por **RevScriptSys** (scripts modulares em Lua sem poluir XMLs antigos).
- **Cliente:** OTClient (v8 / Mehah) — suporte a módulos `.otui`/`.lua`, sprites customizados e efeitos visuais de feitiços.
- **Banco de Dados:** MariaDB / MySQL (Docker local para dev).
- **Ambiente Local:** Docker Compose para subir servidor + banco de dados e testar o boot sem erros de console.

## 2. Estrutura de Pastas do Repositório
```text
tibia-potter/
├── docs/
│   ├── GDD.md                    # Resumo do Game Design Document
│   ├── ARCHITECTURE.md           # Este arquivo (regras e contratos)
│   └── AIDLC.md                  # Esteira de desenvolvimento no Antigravity
├── specs/                        # Uma spec curta por feature antes de codar
│   ├── 001-chapeu-seletor.md
│   └── 002-feiticos-iniciais.md
├── server/                       # Core Canary/TFS
│   └── data-otservbr-global/     # (ou data/) Scripts customizados do Tibia Potter
│       └── scripts/tibia_potter/
│           ├── npcs/             # Chapéu Seletor, Ollivander, Hagrid, etc.
│           ├── spells/           # Feitiços categorizados (dano, cura, controle)
│           ├── systems/          # Sistema de casas, varinhas com cargas, expresso
│           └── lib/              # Funções auxiliares e constantes (storages, IDs)
├── client/                       # Módulos customizados do OTClient
│   └── mods/tibia_potter/
└── scripts/                      # Validações automáticas (lint Lua, check IDs)
```

## 3. Convenções de Código e Contratos (Lua)
- **Storages Reservados (Faixa Exclusiva Tibia Potter):**
  - `60001`: Casa escolhida (`1` = Grifinória, `2` = Sonserina, `3` = Corvinal, `4` = Lufa-Lufa)
  - `60002`: Progresso da quest inicial em Londres
  - `60003`: Acesso liberado ao Expresso de Hogwarts (`0`/`1`)
  - `60010–60099`: Quests e eventos de Hogwarts
- **Faixa de IDs de Itens Customizados:** Definir no `items.xml`/`.otb` sempre a partir de uma faixa reservada para evitar conflito com itens nativos.
- **Nomenclatura:** Arquivos em `snake_case.lua`; constantes globais em `UPPER_SNAKE_CASE`; funções locais com `local function`.
- **Segurança/OpSec:** Nunca commitar credenciais de banco, tokens ou `.env`. Usar `.env.example`.

## 4. Critérios de Validação Automatizada
1. Sintaxe Lua (`luacheck` ou `luac -p`).
2. Verificação de IDs e storages duplicados entre arquivos da pasta `tibia_potter/`.
3. Checagem de XMLs (se houver alteração em `items.xml`, `vocations.xml`, etc.).
4. Boot do servidor em Docker sem warnings/erros críticos no console.
