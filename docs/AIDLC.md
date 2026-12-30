# AIDLC.md - Esteira AI-DLC com Antigravity

## Visão Geral
Ciclo de desenvolvimento orientado por especificação (AI-Driven Development Life Cycle) rodando integralmente no **Antigravity**, mantendo qualidade e escopo pequeno por entrega.

## As 4 Fases por Feature

### Fase 1: Plan / Spec
- **Entrada:** Ideia vinda do GDD (ex.: sistema de casas, feitiço novo, viagem Londres -> Hogwarts).
- **Ação no Antigravity:** Pedir para criar um arquivo em `specs/NNN-nome-da-feature.md` contendo:
  - Objetivo e comportamento esperado.
  - Storages, vocations, itens e coordenadas envolvidas.
  - Critérios de aceite claros (como testar in-game).
- **Regra:** *Não escrever código nessa fase.*

### Fase 2: Build
- **Ação no Antigravity:** Implementar a spec `NNN` seguindo rigorosamente as convenções do `ARCHITECTURE.md`.
- **Foco:** Scripts pequenos, modulares e dentro de `scripts/tibia_potter/`.

### Fase 3: Validate
- **Checagens automáticas via terminal:**
  - `luac -p` / `luacheck` nos arquivos alterados.
  - Script de checagem de storages/IDs duplicados.
  - Teste de inicialização do servidor (Docker) para confirmar que nenhum script quebrou o boot.

### Fase 4: Review & Commit
- Revisão do diff pelo desenvolvedor.
- Atualizar status da spec para `done`.
- Commit atômico por feature: `feat(tibia-potter): implement 001 sorting hat npc`.

## Limites e Contorno
- **Mapas e Sprites:** Feitos visualmente no **Remere's Map Editor (RME)** e **Object Builder**; o Antigravity cuida dos scripts de spawn, teleports, NPCs e mecânicas que usam as coordenadas criadas.
- **Teste de Gameplay / UI:** Validação final in-game no OTClient pelos desenvolvedores.
