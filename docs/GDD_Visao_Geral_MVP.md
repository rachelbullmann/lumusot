# Tibia Potter - Visão Geral e Escopo Inicial (MVP)

## 1. Conceito
Adaptação do universo de Harry Potter (inspirado nos filmes) para a jogabilidade clássica de MMORPG 2D do Tibia.

## 2. Base Técnica
- **Servidor:** The Forgotten Server (TFS) ou Canary (estrutura modular em Lua/XML).
- **Cliente:** OTClient (permite sprites customizados, UI personalizada e efeitos próprios).
- **Workflow:** NotebookLM como cérebro/GDD e Antigravity para estruturação do repositório, scripts Lua, XMLs e testes em fatias pequenas.

## 3. Mecânicas Principais Planejadas
- **Seleção de Casa / Classe:** Sistema inspirado no Chapéu Seletor (NPC ou evento inicial) atribuindo storage/vocation correspondente às 4 casas de Hogwarts (Grifinória, Sonserina, Corvinal, Lufa-Lufa).
- **Sistema de Magia e Runas:** Adaptação das runas do Tibia para grimórios ou varinhas com cargas. Cada feitiço consome mana e exige um nível específico.
- **Categorização de Feitiços:** Separação por elementos e utilidade (dano, cura e controle de grupo).

## 4. Cidades e Mapa Inicial
- **Londres** (área inicial/hub trouxa e acesso ao mundo bruxo).
- **Hogwarts** (pátio, áreas comuns das casas e progressão inicial).

## 5. Próximos Passos Sugeridos
1. Definir a base exata do servidor (Canary vs TFS) e versões compatíveis.
2. Detalhar bônus/passivas de cada uma das 4 casas.
3. Criar tabela de balanceamento dos primeiros 5 a 10 feitiços (nome, mana, nível, cooldown, efeito).
4. Planejar a transição de mapa Londres -> Hogwarts (ex.: Expresso de Hogwarts ou NPC).
