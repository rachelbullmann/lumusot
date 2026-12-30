# Sprites 2D — LumusOT

Organização oficial das artes 2D (PNGs e arquivos editáveis) antes de empacotar no **Object Builder** (`.spr` / `.dat`) para o **OTClient**:

- `outfits/` — personagens, capas das 4 Ordens (`solis`, `umbra`, `aether`, `terra`) e NPCs (ex.: `oraculo_selecao.png`).
- `items/` — ícones 32×32 px de varinhas, grimórios, poções, capas e drops das criaturas (`50001`–`50045`).
- `effects/` — frames de efeitos visuais dos feitiços (*Exarmare*, *Ignis*, *Torpor*, *Scutum*, etc.).
- `monsters/` — sprites das 8 criaturas iniciais da Spec 006.
- `raw/` — arquivos editáveis originais (`.ase` / `.aseprite`) e pranchas completas antes do recorte.

## Padrão Recomendado (OpenTibia / OTClient)
- **Tamanho:** `32×32 px` para itens/pisos e `32×32 px` ou `64×64 px` para outfits e efeitos.
- **Fundo:** transparente (PNG com canal alfa) ou magenta chapado (`#FF00FF`) para recorte no LibreSprite/Aseprite/Object Builder.
- **Nomenclatura:** `snake_case.png` sem acentos (ex.: `varinha_basica.png`, `grimorio_exarmare.png`, `outfit_solis.png`).
