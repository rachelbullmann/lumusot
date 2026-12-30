# BACKLOG.md — LumusOT (MVP)

Planejamento ordenado por dependência técnica, já 100% rebrandado para **LumusOT** (IP original conforme Spec 009 e Arquitetura Desacoplada da Spec 003 Atualizada).

## Fase 1 — Fundação e Infraestrutura (Ambos)
- [x] **[LumusOT] Criar repositório `lumusot` no GitHub e subir `docs/`, `specs/` (001–009) e `AGENT.md`** — Fundação — Dev A
- [x] **[LumusOT] Configurar `.gitignore`, `.env.example` e `docker-compose.yml` (MariaDB + Canary/TFS)** — Fundação — Dev A
- [ ] **[LumusOT] Instalar RME, Object Builder, Aseprite/LibreSprite e OTClient local** — Fundação — Dev B
- [ ] **[LumusOT] Validar boot do servidor em Docker e conexão do OTClient local** — Fundação — Ambos

## Fase 2 — Core Lua, Ordens, Vocações e Magias (Dev A)
- [x] **[LumusOT] Criar biblioteca central `lumusot_constants.lua` (storages `60001`–`60005`, `60020`–`60039`, IDs e coordenadas)** — Servidor & Scripts — Dev A
- [x] **[LumusOT] Configurar Spec 003 Atualizada: 4 Ordens (`storage 60001`: Solis, Umbra, Aether, Terra) desacopladas das 4 Vocações (`storage 60004`: Guardião/Duelista, Arquimago/Feiticeiro, Curandeiro/Herbalista, Sentinel/Atirador)** — Servidor & Scripts — Dev A
- [x] **[LumusOT] Implementar Spec 001: NPC Oráculo de Seleção (`oraculo_selecao.lua`, `storage 60001`)** — Servidor & Scripts — Dev A
- [x] **[LumusOT] Implementar Specs 002 e 005: 8 feitiços em Latim (*Exarmare*, *Ignis*, *Torpor*, *Scutum*, *Sanare*, *Scindere*, *Glacies*, *Salus*) e leitura de Grimórios (`storages 60020–60039`)** — Servidor & Scripts — Dev A

## Fase 3 — NPCs do MVP e Criaturas (Dev A)
- [x] **[LumusOT] Implementar Spec 007: NPCs essenciais em `server/data/scripts/lumusot/npcs/` (Mestre Vaelen, Guarda-Portões Bram, Alfaiate Clara, Curandeira Elena e Condutor Silas)** — Servidor & Scripts — Dev A
- [x] **[LumusOT] Implementar Spec 006: 8 criaturas iniciais com loot e drop de Grimórios (~1% a 3%) em `server/data/scripts/lumusot/monsters/` (Rato Mágico, Gnomo de Jardim, Diabrete, Bicho-Papão, Aranha da Floresta, Trasgo Menor, Serpente das Sombras e Dementador Menor)** — Servidor & Scripts — Dev A
- [x] **[LumusOT] Rodar validação AI-DLC (sintaxe Lua, check de IDs/storages duplicados e auditoria anti-DMCA)** — Servidor & Scripts — Dev A

## Fase 4 — Mapa RME, Sprites e OTClient (Dev B)
- [ ] **[LumusOT] Mapear Salão de Seleção inicial (spawn seguro do Oráculo de Seleção)** — Mapa RME & OTClient — Dev B
- [ ] **[LumusOT] Mapear Vila Arcana / Mercado das Relíquias (Mestre Vaelen, Alfaiate Clara, Estação do Expresso Astral e esgotos)** — Mapa RME & OTClient — Dev B
- [ ] **[LumusOT] Mapear Academia de Aethelgard (pátio, Ala Médica da Curandeira Elena, estação e Salas Comunais das 4 Ordens)** — Mapa RME & OTClient — Dev B
- [ ] **[LumusOT] Delimitar zonas de caça da Spec 006 e enviar coordenadas `(x, y, z)` ao Dev A para atualizar `lumusot_constants.lua`** — Mapa RME & OTClient — Dev B
- [x] **[LumusOT] Criar/adaptar outfits das 4 Ordens (Solis, Umbra, Aether, Terra) em 64×64 RGBA com animações Idle + Walk (`client/sprites/outfits/` + `scripts/recolor_orders.py`)** — Sprites — Ambos
- [ ] **[LumusOT] Criar sprites do Oráculo de Seleção, varinhas e grimórios (32×32 px)** — Sprites (Aseprite/LibreSprite) — Dev B
- [ ] **[LumusOT] Criar efeitos visuais de *Exarmare*, *Ignis*, *Torpor* e *Scutum*** — Sprites & OTClient — Dev B
- [ ] **[LumusOT] Empacotar PNGs no Object Builder (`.spr` / `.dat`) e testar no OTClient** — Sprites & OTClient — Dev B

## Fase 5 — Integração e Testes In-Game (Ambos)
- [ ] **[LumusOT] Testar fluxo: personagem novo → Oráculo de Seleção (`storage 60001`) → relogar e checar persistência** — Integração & QA — Ambos
- [ ] **[LumusOT] Testar Mestre Vaelen (`storage 60002` + vocação `60004`) → Guarda-Portões Bram (`storage 60003`) → Condutor Silas (Vila Arcana ↔ Academia de Aethelgard)** — Integração & QA — Ambos
- [ ] **[LumusOT] Testar combate contra as 8 criaturas, cura com Curandeira Elena e aprendizado de feitiços via Grimório** — Integração & QA — Ambos

## Fase 6 — Pós-MVP (Próxima Onda)
- [x] **[LumusOT] Registrar itens customizados `items_lumusot.xml` (IDs `50001`–`50045` + cross-check no validador AI-DLC)** — Servidor & Scripts — Dev A
- [x] **[LumusOT] Implementar Spec 008: Especializações / Promotions Nível 20+ (`storage 60005` — NPC Arquimestre Doran, Auror e Mestre em Poções com `!destilar`)** — Servidor & Scripts — Dev A
- [ ] **[LumusOT] Implementar Fase 2 da Spec 005: Aulas na Academia de Aethelgard com professores** — Servidor & Scripts — Dev A
- [x] **[LumusOT] Criar módulo base do OTClient (`client/mods/lumusot/`) para HUD de Ordem, Vocação, Promotion, barra de feitiços e sync via ExtendedOpcode 201** — Cliente & UI — Dev A
