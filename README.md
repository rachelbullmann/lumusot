# LumusOT — Guia de Instalação e Testes Locais (MVP)

MMORPG 2D baseado na engine OpenTibia (Canary/TFS + OTClient), ambientado em uma academia de magia com IP original (**Spec 009**).

- **Nunca jogou antes?** Leia o guia simples para iniciantes sem termos técnicos em [COMO_JOGAR.md](COMO_JOGAR.md).
- **Quer subir rápido no Windows?** Dê duplo clique em `start-lumusot.bat` (com o Docker Desktop aberto) e acesse `http://localhost:8080`.

## 1. Estratégia do MVP (Base Tradicional Primeiro)
- O servidor sobe **imediatamente sobre uma base estável de Canary + MariaDB + OTClient padrão** usando o mapa e os sprites nativos (`LUMUSOT.USE_CUSTOM_ITEMS = false` em `lumusot_constants.lua`), sem exigir `.spr`/`.dat` ou mapa customizado no primeiro dia.
- Todos os sistemas do **LumusOT** (Ordens `60001`, Vocações desacopladas `60004`, 8 feitiços em Latim `60020–60027`, Grimórios, 7 NPCs, 8 criaturas, Promotions `60005` e Painel Arcano `Ctrl+L` no OTClient) já rodam sobre essa base.
- A ala customizada da **Academia de Aethelgard** (RME) e sprites 45° próprios entram de forma incremental depois que o servidor estiver testado no ar.

## 2. Pré-requisitos
- **Git** instalado na máquina.
- **Docker Desktop** (com suporte a `docker compose`) para subir o banco MariaDB e o servidor Canary/TFS.
- **Python 3** para rodar o validador automático AI-DLC (`scripts/validate_lumusot.py`).
- **OTClient (Mehah ou v8)** com os arquivos padrão compatíveis com a versão do Canary (copie a pasta `client/mods/lumusot/` para `mods/` do seu OTClient para ativar o Painel Arcano com `Ctrl+L`).

## 2. Instalação Rápida (Ambiente Local de Testes)

### Passo 1 — Clonar o repositório
```powershell
git clone https://github.com/rachelbullmann/lumusot.git
cd lumusot
```

### Passo 2 — Configurar variáveis de ambiente
- Copie o arquivo de exemplo `.env.example` para `.env`:
```powershell
Copy-Item .env.example .env
```
- Ajuste as senhas de banco (`MYSQL_ROOT_PASSWORD` e `MYSQL_PASSWORD`) se desejar. Nunca commite o arquivo `.env`.

### Passo 3 — Rodar validação AI-DLC antes de subir
- Verifica sintaxe/estrutura de todos os 25 scripts Lua, duplicidade de storages/IDs, integridade de XMLs e auditoria anti-DMCA (Spec 009):
```powershell
python scripts/validate_lumusot.py
```
- Resultado esperado: `VALIDAÇÃO AI-DLC CONCLUÍDA: 0 erros, 0 duplicidades, 0 termos de terceiros (Spec 009 OK).`

### Passo 4 — Subir Banco de Dados e Servidor no Docker
```powershell
docker compose up -d
```
- Para acompanhar o console de inicialização e confirmar que os scripts em `server/data/scripts/lumusot/` carregaram sem erros:
```powershell
docker compose logs -f lumusot-server
```
- Para parar os containers após os testes:
```powershell
docker compose down
```

## 3. Conectar com o OTClient para Testar
- Abra o **OTClient (Mehah / v8)** com os arquivos `.spr` e `.dat` compatíveis com a versão do servidor.
- Configure o login local:
  - **IP / Host:** `127.0.0.1`
  - **Porta de Login:** `7171`
  - **Porta do Jogo:** `7172`
- Entre com uma conta/personagem de teste cadastrada no MariaDB (`lumusot`).

## 4. Roteiro de Testes do MVP In-Game
- **Teste 1 — Seleção de Ordem (`storage 60001`):**
  - Fale `hi` com o **Oráculo de Seleção** e escolha entre `solis`, `umbra`, `aether` ou `terra`.
  - Confirme com `sim`, relogue e verifique que a Ordem persiste e não permite troca.
- **Teste 2 — Vocação Desacoplada e Primeira Varinha (`storage 60004` e `60002`):**
  - Fale `hi` com o **Mestre Vaelen** na Vila Arcana.
  - Escolha o arquétipo (`guardiao`, `arquimago`, `curandeiro` ou `sentinel`) e diga `varinha` para receber a Varinha Básica (apenas 1 vez por personagem).
- **Teste 3 — Bilhete e Viagem do Expresso Astral (`storage 60003`):**
  - Fale `bilhete` com o **Guarda-Portões Bram** (exige Ordem + Varinha) para liberar o acesso e receber poções iniciais.
  - Fale `academia` com o **Condutor Silas** para viajar à Academia de Aethelgard e `vila` para retornar à Vila Arcana.
- **Teste 4 — Combate, Cura e Grimórios (`storages 60020–60027`):**
  - Teste o feitiço inicial `sanare` (desbloqueado no login).
  - Use um Grimório (IDs `50020`–`50027`) para aprender um feitiço (`exarmare`, `ignis`, `torpor`, `scutum`, `scindere`, `glacies`, `salus`) e tente usar novamente para validar o bloqueio de duplicidade.
  - Teste a cura (`curar`) e loja (`trade`) na **Curandeira Elena** e a capa da Ordem (`capa`) na **Alfaiate Clara**.

## 5. Estrutura Principal do Repositório
- `AGENT.md` — regras oficiais, storages, diretriz anti-DMCA e fluxo AI-DLC.
- `BACKLOG.md` — lista ordenada de tarefas do MVP (Dev A, Dev B e QA).
- `docs/` — GDD, arquitetura, referência de mercado (RubinOT) e pipeline de arte.
- `specs/` — especificações numeradas (`001` a `009`).
- `server/data/scripts/lumusot/` — código Lua modular (RevScriptSys):
  - `lib/` — constantes, storages, IDs e coordenadas (`lumusot_constants.lua`).
  - `systems/` — ordens/vocações desacopladas e leitura de Grimórios.
  - `spells/` — 8 feitiços em Latim.
  - `npcs/` — 6 NPCs essenciais do MVP.
  - `monsters/` — 8 criaturas iniciais com drops de Grimórios.
- `scripts/validate_lumusot.py` — validador automático AI-DLC.
