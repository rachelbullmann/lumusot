# AGENT.md — Diretrizes e Arquitetura do LumusOT

## 1. Visão Geral e Marca
- **Nome Oficial:** `LumusOT` (comunidade/OTServ) e `Lumus Online` (visão futura de expansão/Steam).
- **Gênero e Engine:** MMORPG 2D baseado na engine OpenTibia (Canary/TFS + OTClient), ambientado em uma academia de magia com IP original.
- **Diretriz Jurídica (Zero Risco de DMCA):**
  - Nunca utilizar nomes registrados de obras de terceiros (como franquias conhecidas de magia ou do próprio jogo base) em scripts, diálogos, itens, mapas ou documentação.
  - Todo conteúdo deve seguir integralmente o rebranding original definido na **Spec 009**.
- **Referência de Mercado e Produto:**
  - Benchmark de operação, cliente próprio, qualidade de vida (QoL), Linked Tasks, monetização sustentável (VIP/cosméticos, sem pay-to-win tóxico) e engajamento com streamers: **RubinOT**.
- **Estratégia de Entrega do MVP (Base Tradicional Primeiro → Customização Incremental):**
  - Subir primeiro uma base estável padrão de **Canary/TFS + MariaDB (Docker) + OTClient** usando o mapa e os sprites padrão já funcionais (`LUMUSOT.USE_CUSTOM_ITEMS = false`).
  - Manter integralmente a arquitetura do LumusOT (Spec 009, Ordens `60001`, Vocações desacopladas `60004`, feitiços em Latim `60020–60039`, NPCs e Promotions `60005`) rodando sobre essa base.
  - Personalizar gradualmente a ala customizada da **Academia de Aethelgard**, novos sprites 45° e sistemas avançados sem travar o servidor no ar.

## 2. Arquitetura de Storages Oficiais
- **Casa / Ordem (`storage 60001`)** — Identidade, RP, Sala Comunal e Passiva Leve (~5%):
  - `1` = **Solis** (defesa / resistência / bônus leve no *Scutum*)
  - `2` = **Umbra** (crítico leve / velocidade)
  - `3` = **Aether** (regeneração / economia de mana)
  - `4` = **Terra** (cura / eficiência de poções)
- **Vocação / Arquétipo de Combate (`storage 60004`)** — Totalmente **DESACOPLADA** da Ordem:
  - `1` = **Guardião / Duelista** (+15 HP / +5 Mana)
  - `2` = **Arquimago / Feiticeiro** (+5 HP / +30 Mana)
  - `3` = **Curandeiro / Herbalista** (+5 HP / +30 Mana)
  - `4` = **Sentinel / Atirador** (+10 HP / +15 Mana)
- **Progressão e Viagem:**
  - `storage 60002` = Quest inicial
  - `storage 60003` = Bilhete/acesso do **Expresso Astral** (Vila Arcana ↔ Academia de Aethelgard)
  - `storage 60005` = Especialização / Promotion Nível 20+ (**Auror** ou **Mestre em Poções**, aberta a qualquer Ordem)
- **Feitiços (`storages 60020–60039`)** — Nomenclatura em Latim, livre de marca:
  - **Exarmare:** dano + desarme curto
  - **Ignis:** fogo em cone
  - **Torpor:** dano + stun curto
  - **Scutum:** escudo temporário
  - **Sanare:** cura própria
  - **Scindere:** dano + sangramento
  - **Glacies:** gelo + slow
  - **Salus:** cura em alvo/área

## 3. Conteúdo Principal do MVP
- **Cidades e Regiões:**
  - **Vila Arcana / Mercado das Relíquias:** hub urbano inicial
  - **Academia de Aethelgard:** escola de magia e centro de progressão
- **NPCs Essenciais:**
  - **Oráculo de Seleção:** define a Ordem (`storage 60001`)
  - **Mestre Vaelen:** varinhas
  - **Guarda-Portões Bram:** libera o bilhete do Expresso Astral (`storage 60003`)
  - **Alfaiate Clara:** capas e uniformes
  - **Curandeira Elena:** ala médica
  - **Condutor Silas:** transporte bidirecional via Expresso Astral
- **8 Criaturas Iniciais:**
  - Rato Mágico
  - Gnomo de Jardim
  - Diabrete
  - Bicho-Papão
  - Aranha da Floresta
  - Trasgo Menor
  - Serpente das Sombras
  - Dementador Menor
- **Economia e Loots Base:**
  - Moedas: Cobre, Prata e Ouro
  - Drops de Grimórios: ~1% a 3% nas criaturas iniciais

## 4. Fluxo de Trabalho (AI-DLC)
- Seguir sempre o ciclo: **Plan/Spec → Build → Validate → Commit**.
- **Validação obrigatória antes de encerrar alterações em scripts Lua:**
  - Rodar verificação de sintaxe (`luac -p` e/ou `luacheck`).
  - Conferir que não há IDs ou storages duplicados ou fora das faixas reservadas.
  - Exibir o `git diff` para aprovação antes de realizar o commit.
- **Padrão de Comunicação e Documentação:**
  - Manter respostas, especificações e documentos sempre em formato de **listas** (evitar tabelas).
