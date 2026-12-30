# HANDOFF.md — Guia de Continuidade do LumusOT (Para o Próximo Dev / Antigravity)

Este documento consolida o estado atual exato do projeto **LumusOT** para que o próximo desenvolvedor e o próximo agente **Antigravity** continuem sem perda de contexto.

## 1. Regras Obrigatórias do Projeto
- Ler sempre [AGENT.md](AGENT.md) e [BACKLOG.md](BACKLOG.md) antes de qualquer alteração.
- **Diretriz Jurídica (Spec 009 — Zero DMCA):** nunca usar nomes registrados de terceiros (ex.: nomes de *Harry Potter* ou *Tibia*) em código, diálogos, itens, mapas ou site. Tudo usa a IP original do **LumusOT / Academia de Aethelgard**.
- **Arquitetura Desacoplada (Spec 003 Atualizada):**
  - `storage 60001` = **Ordem** (`1`=Solis, `2`=Umbra, `3`=Aether, `4`=Terra — identidade, RP e passiva ~5%).
  - `storage 60004` = **Vocação / Arquétipo de Combate** (`1`=Guardião/Duelista, `2`=Arquimago/Feiticeiro, `3`=Curandeiro/Herbalista, `4`=Sentinel/Atirador).
  - `storage 60002` = Quest inicial / Varinha Básica.
  - `storage 60003` = Bilhete do Expresso Astral.
  - `storage 60005` = Especialização / Promotion Nível 20+ (`1`=Auror, `2`=Mestre em Poções).
  - `storages 60020–60039` = Feitiços em Latim (*Exarmare*, *Ignis*, *Torpor*, *Scutum*, *Sanare*, *Scindere*, *Glacies*, *Salus*).
  - `storages 60040–60042` = Linked Tasks estilo RubinOT (`!tasks`).
- **Estratégia Atual:** Base Tradicional Primeiro (Canary 3.7 + MariaDB + OTClient 4.2 com mapa e sprites padrão rodando estáveis) → Customização Incremental da Academia de Aethelgard e sprites 45°.
- **Fluxo AI-DLC:** sempre rodar `python scripts/validate_lumusot.py` (0 erros, 0 duplicidades, 0 termos de terceiros) antes de commitar/publicar e manter respostas/docs em **listas** (evitar tabelas).

## 2. O Que Já Está Pronto, Validado e Rodando (100% das Specs 001–009)
- **Infraestrutura Docker (`docker-compose.yml` + `start-lumusot.bat` / `stop-lumusot.bat`):**
  - `lumusot-mariadb` (`mariadb:11.4`, porta `3306`)
  - `lumusot-server` (`ghcr.io/opentibiabr/canary:latest` 3.7, portas `7171–7175`, boot validado com `0` erros Lua e `0` warnings)
  - `lumusot-web` (PHP 8.3 + Apache em `http://localhost:8080`, cadastro real de contas/personagens no MariaDB, status online ao vivo, ranking, guia para iniciantes e webservice `/login.php` compatível com OTClient 4.2)
- **Servidor (`server/data/scripts/lumusot/` — 34 scripts Lua + 2 XMLs):**
  - `lib/lumusot_constants.lua` — constantes, storages, modo nativo (`USE_CUSTOM_ITEMS = false`) e custom (`true`).
  - `systems/` — `vocations_and_orders.lua`, `grimoires.lua`, `promotions.lua` (`!destilar`), `client_sync.lua` (ExtendedOpcode `215`), `linked_tasks.lua` (`!tasks`) e `gm_setup.lua` (`!lumusot_setup`).
  - `spells/` — os 8 feitiços em Latim (`exarmare`, `ignis`, `torpor`, `scutum`, `sanare`, `scindere`, `glacies`, `salus`).
  - `npcs/` — 10 NPCs completos (Oráculo de Seleção, Mestre Vaelen, Guarda-Portões Bram, Alfaiate Clara, Curandeira Elena, Condutor Silas, Arquimestre Doran, Professora Lyra, Professor Ignazio, Professora Selene).
  - `monsters/` — 8 criaturas iniciais com loot e drops de Grimórios (~1% a 2%).
  - `server/data/XML/` — `vocations_lumusot.xml` e `items_lumusot.xml` (`50001`–`50045`).
- **Cliente Próprio (`client/` + `scripts/build_lumusot_client.ps1`):**
  - Módulo OTClient `client/mods/lumusot/` (**Painel Arcano `Ctrl+L`**).
  - `client/config/init.lua` já apontando para `http://127.0.0.1:8080/login.php` com `clientAssets` automático e nome `LumusOT — Academia de Aethelgard`.
  - Arte oficial da Academia de Aethelgard em `web/public/assets/background.jpg` (e gerada em PNG no build local).
- **Documentação:** `AGENT.md`, `BACKLOG.md`, `README.md`, `COMO_JOGAR.md`, `docs/`, `specs/` (001–009).

## 3. Pontos Técnicos Já Resolvidos (Não Repetir Esses Erros!)
- **Canary 3.7 env vars:** a imagem usa `CANARY_DB_HOST`, `CANARY_DB_NAME`, `CANARY_DB_USER`, `CANARY_DB_PASSWORD` (e não `MYSQL_*`), e os scripts montam em `/canary/data-otservbr-global/scripts/lumusot`.
- **Ordem de carga Lua no Canary:** manter o guard `if not LUMUSOT then dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua") end` no topo dos scripts que usam `LUMUSOT` no carregamento.
- **TalkActions no Canary 3.7:** toda `TalkAction` exige `:groupType("god")` ou `:groupType("normal")` antes de `:register()`.
- **ExtendedOpcode no OTClient 4.2:** usar opcode **`215`** (o `201` já é ocupado internamente pelo OTClient 4.2).
- **Apache/PHP env var:** usar `LUMUSOT_SERVER_NAME` no PHP (o Apache sobrescreve `SERVER_NAME` com o host HTTP).
- **OTClient DirectX vs OpenGL no Windows:** se o executável DirectX engasgar cliques/digitação em alguma placa de vídeo, trocar para `otclient-windows-solution-opengl.zip` (mesma release `4.2`).

## 4. Como Subir Tudo na Máquina do Sócio (5 Minutos)
- **1.** Fazer **Fork** de `https://github.com/rachelbullmann/lumusot` e clonar o fork localmente.
- **2.** Abrir o **Docker Desktop** e dar duplo clique em `start-lumusot.bat` (abre `http://localhost:8080`).
- **3.** Rodar no PowerShell `.\scripts\build_lumusot_client.ps1` para montar o cliente próprio `LumusOT-Client\LumusOT.exe`.
- **4.** Abrir `LumusOT-Client\LumusOT.exe`, aceitar a atualização inicial de assets, logar com `@god` / `god` e digitar `!lumusot_setup` para invocar os 10 NPCs e testar tudo!

## 5. Próximos Passos Prioritários (Ver `BACKLOG.md`)
- **1. QA In-Game:** validar login, `!lumusot_setup`, seleção de Ordem (`60001`), Vocação (`60004`), Grimórios, Linked Tasks (`!tasks`) e Painel Arcano (`Ctrl+L`).
- **2. Mapa Incremental (RME):** anexar a ala customizada da **Academia de Aethelgard** e **Salão de Seleção** no mapa e atualizar `LUMUSOT.POSITIONS` em `lumusot_constants.lua`.
- **3. Arte 45° Oblíqua:** criar outfits na projeção oblíqua 45° do OpenTibia (LibreSprite + Object Builder) e, quando prontos, ativar `LUMUSOT.USE_CUSTOM_ITEMS = true`.
- **4. Preparação para VPS (Produção):** desligar `CANARY_TEST_ACCOUNTS=false`, limpar contas de teste no MariaDB, travar porta `3306` em `127.0.0.1`, configurar domínio HTTPS e apontar `init.lua` para o domínio oficial.
