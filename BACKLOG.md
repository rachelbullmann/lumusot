# BACKLOG.md — LumusOT (Estratégia: Base Tradicional Primeiro → Customização Incremental)

Planejamento atualizado para colocar uma **base estável de OTServ (Canary/TFS + Docker + OTClient)** no ar rapidamente com mapa e sprites padrão, mantendo 100% da arquitetura original do **LumusOT** (Spec 009, Ordens `60001`, Vocações desacopladas `60004`, feitiços em Latim `60020–60039` e NPCs).

## Fase 1 — Base Tradicional no Ar (Prioridade Máxima — MVP Jogável)
- [x] **[LumusOT] Criar repositório `lumusot` no GitHub com `docs/`, `specs/` (001–009) e `AGENT.md`** — Fundação
- [x] **[LumusOT] Configurar `.gitignore`, `.env.example` e `docker-compose.yml` (MariaDB + Canary)** — Fundação
- [x] **[LumusOT] Adaptar `lumusot_constants.lua` com modo nativo (`USE_CUSTOM_ITEMS = false`) para boot imediato sem precisar de `.spr`/`.dat` customizados** — Servidor & Scripts
- [x] **[LumusOT] Subir Canary + MariaDB localmente via `docker compose up -d` e validar boot limpo no console (0 erros Lua, `LumusOT server online!`)** — Infra & QA
- [ ] **[LumusOT] Conectar com o OTClient padrão (mapa/sprites nativos) em `127.0.0.1:7171` e carregar o módulo `client/mods/lumusot/` (`Ctrl+L`)** — Cliente & QA

## Fase 2 — Sistemas LumusOT já Prontos para Testar na Base Padrão
- [x] **[LumusOT] Ordens (`storage 60001`: Solis, Umbra, Aether, Terra) desacopladas das Vocações (`storage 60004`)** — Servidor & Scripts
- [x] **[LumusOT] 8 feitiços em Latim (*Exarmare*, *Ignis*, *Torpor*, *Scutum*, *Sanare*, *Scindere*, *Glacies*, *Salus*) e leitura de Grimórios (`60020–60027`)** — Servidor & Scripts
- [x] **[LumusOT] 7 NPCs do MVP + Promotion (Oráculo de Seleção, Mestre Vaelen, Guarda-Portões Bram, Alfaiate Clara, Curandeira Elena, Condutor Silas e Arquimestre Doran)** — Servidor & Scripts
- [x] **[LumusOT] 8 criaturas iniciais com drops de Grimórios (~1% a 2%)** — Servidor & Scripts
- [x] **[LumusOT] Spec 008: Promotions Nível 20+ (`storage 60005` — Auror e Mestre em Poções com `!destilar`)** — Servidor & Scripts
- [x] **[LumusOT] Módulo OTClient (`client/mods/lumusot/`) + sincronização via ExtendedOpcode `201`** — Cliente & UI
- [x] **[LumusOT] Validador AI-DLC (`scripts/validate_lumusot.py`) cobrindo Lua, XMLs e auditoria anti-DMCA** — Qualidade

## Fase 3 — Testes In-Game na Base Padrão (Checklist de Validação)
- [ ] **[LumusOT] Posicionar os NPCs do LumusOT na cidade inicial padrão (ou via comando GM `/n`) e testar Oráculo de Seleção (`60001`) + persistência ao relogar** — QA In-Game
- [ ] **[LumusOT] Testar Mestre Vaelen (`60004` + `60002`) → Guarda-Portões Bram (`60003`) → Condutor Silas (teleporte bidirecional)** — QA In-Game
- [ ] **[LumusOT] Testar combate, cura na Curandeira Elena, leitura de Grimório e Painel Arcano (`Ctrl+L`) no OTClient** — QA In-Game

## Fase 4 — Customização Incremental (Pós-Boot, no seu Ritmo)
- [ ] **[LumusOT] Anexar ala customizada da Academia de Aethelgard e Salão de Seleção no mapa via RME e atualizar `LUMUSOT.POSITIONS`** — Mapa RME
- [x] **[LumusOT] Implementar Fase 2 da Spec 005: NPCs professores de aulas na Academia de Aethelgard (Professora Lyra, Professor Ignazio, Professora Selene)** — Servidor & Scripts
- [x] **[LumusOT] Implementar Linked Tasks / QoL inspirado no RubinOT (`!tasks`, 8 etapas encadeadas com as criaturas da Spec 006)** — Servidor & Cliente
- [ ] **[LumusOT] Substituir sprites padrão por sprites 45° customizados (`USE_CUSTOM_ITEMS = true` + `items_lumusot.xml` + Object Builder `.spr`/`.dat`)** — Arte & Cliente
