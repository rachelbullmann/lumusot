# Checklist de Tarefas do MVP — Tibia Potter (2 Devs)

Divisão sugerida para dois desenvolvedores (ex.: **Dev A — Backend/Esteira/Antigravity** e **Dev B — Mundo/Mapa RME/Arte & Cliente**), permitindo avançar em paralelo sem travar dependências.

## 1. Fundação & Repositório (Ambos)
- [ ] **Dev A:** Criar repositório privado `tibia-potter` no GitHub com a árvore de pastas definida em `ARCHITECTURE.md`.
- [ ] **Dev A:** Subir `docs/ARCHITECTURE.md`, `docs/AIDLC.md` e as specs (`001` a `007`) no repositório.
- [ ] **Dev A:** Configurar `.env.example` e `docker-compose.yml` com MariaDB/MySQL + base do servidor (Canary ou TFS 1.4+).
- [ ] **Dev B:** Instalar/configurar **Remere's Map Editor (RME)**, **Object Builder**, **Aseprite/LibreSprite** e **OTClient** local.
- [ ] **Ambos:** Testar conexão local do OTClient no servidor em Docker antes de iniciar alterações customizadas.

## 2. Servidor, Scripts & Antigravity (Foco: Dev A)
- [ ] **Spec 001 (`chapeu_seletor.lua`):** Implementar NPC Chapéu Seletor gravando `storage 60001` (4 casas) sem permitir troca após escolha.
- [ ] **Spec 003 (Vocações/Casas):** Configurar ganho de HP/Mana e bônus base das 4 casas (Grifinória, Sonserina, Corvinal, Lufa-Lufa).
- [ ] **Spec 002 e 005 (Feitiços e Grimórios):** Implementar feitiço básico de varinha, *Episkey* e estrutura dos 8 feitiços iniciais + leitura de Grimórios (`storage 60020–60039`).
- [ ] **Spec 006 (Monstros):** Criar os 8 scripts em `scripts/tibia_potter/monsters/` (`snake_case.lua`) com loot e drop de Grimórios.
- [ ] **Spec 007 (NPCs):** Implementar `olivaras.lua`, `hagrid.lua`, `madam_malkin.lua`, `enfermaria.lua` e `condutor_expresso.lua`.
- [ ] **Validação (AI-DLC):** Rodar `luac -p` / `luacheck`, checagem de storages/IDs duplicados e validar boot limpo no console do servidor.

## 3. Mapa RME & Coordenadas (Foco: Dev B)
- [ ] **Salão de Seleção (Spawn Inicial):** Montar área inicial segura para o NPC Chapéu Seletor.
- [ ] **Londres / Beco Diagonal:** Mapear hub seguro com lojas do Olivaras, Madam Malkin, Plataforma 9¾ e saída para esgotos (Rato Mágico).
- [ ] **Hogwarts (Área Inicial):** Mapear pátio, Ala Hospitalar (Enfermaria), estação de chegada e portas/áreas comuns das 4 casas.
- [ ] **Zonas de Caça (Spec 006):** Delimitar áreas separadas para Gnomos, Diabretes, Bicho-Papão, Aranha da Floresta, Trasgo, Serpente das Sombras e Dementador.
- [ ] **Handoff de Coordenadas:** Anotar e passar ao Dev A a lista de coordenadas `(x, y, z)` de spawns, teleports do Expresso e portas de casa (`storage 60001`).

## 4. Sprites, Arte & OTClient (Foco: Dev B)
- [ ] **Outfits das 4 Casas:** Criar/adaptar variações de capa/uniforme (Grifinória, Sonserina, Corvinal, Lufa-Lufa).
- [ ] **Itens Essenciais:** Criar sprites do Chapéu Seletor, 3–4 varinhas iniciais e grimórios (usando PixelLab/Scenario/Retro Diffusion + ajustes no Aseprite/LibreSprite).
- [ ] **Efeitos de Feitiços:** Preparar efeitos visuais para *Expelliarmus*, *Incendio*, *Stupefy* e *Protego*.
- [ ] **Empacotamento:** Importar PNGs no **Object Builder**, atualizar `.spr`/`.dat` e validar carregamento sem bugs no OTClient.

## 5. Integração & Teste In-Game (Ambos)
- [ ] Criar personagem novo → escolher casa no Chapéu Seletor → relogar e confirmar persistência.
- [ ] Visitar Olivaras → pegar primeira varinha → falar com Hagrid → liberar bilhete do Expresso (`storage 60003`).
- [ ] Viajar Londres ↔ Hogwarts pelo Condutor do Expresso.
- [ ] Testar combate contra as primeiras criaturas, cura na Enfermaria e aprendizado de feitiço via Grimório.
