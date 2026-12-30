# Pipeline de Arte, Sprites e Mapas — Tibia Potter

## 1. Papel do Antigravity vs. Ferramentas Visuais
- **Antigravity:** Não gera imagens, sprites nem edita mapas visuais. Fica responsável por código (Lua, XML, JSON, `.otui`), estrutura do repositório, validações, spawns e scripts que consomem as coordenadas `(x, y, z)` geradas no mapa.
- **Softwares Visuais + IAs de Pixel Art:** Usados para criar, limpar, animar, empacotar sprites e montar o mapa `.otbm`.

## 2. Stack de Ferramentas Visuais (Sprites & Mapas)
### Sprites (32x32 px ou 64x64 px — perspectiva 3/4 *top-down oblíqua*)
- **Geração com IA:** **PixelLab**, **Scenario** ou **Retro Diffusion** (mais indicadas que IAs genéricas por respeitarem grade de pixels e paleta consistente).
- **Edição, Limpeza e Animação:** **Aseprite** (padrão da indústria para frames de caminhada e efeitos) ou **LibreSprite** (alternativa gratuita).
- **Empacotamento no Cliente/Servidor:** **Object Builder** (importa os PNGs nos arquivos `.spr` e `.dat` lidos pelo OTClient e Canary/TFS).

### Mapas (Londres, Beco Diagonal, Hogwarts)
- **Editor Principal:** **Remere's Map Editor (RME)** para criar o arquivo `.otbm` (pisos, paredes, salões, teleports e spawns).
- **Integração com Código:** Após posicionar áreas e portas no RME, exportar/anotar as coordenadas `(x, y, z)` para o Antigravity implementar regras (ex.: checagem de casa via `storage 60001`, Expresso de Hogwarts, NPCs).

## 3. Lista de Sprites Mínimos para o MVP
Para não travar o desenvolvimento na arte, **reaproveitar a base de pisos e paredes do Tibia** no início e focar apenas nos itens que dão identidade ao universo de Harry Potter:

1. **Outfits / Capas das 4 Casas** (Grifinória, Sonserina, Corvinal e Lufa-Lufa) — variações simples de cor/brasão no uniforme.
2. **Chapéu Seletor** (sprite do NPC/objeto de seleção inicial).
3. **3 a 4 Varinhas e Grimórios** (itens equipáveis e consumíveis/cargas).
4. **Efeitos Visuais dos Primeiros Feitiços:** *Expelliarmus*, *Incendio*, *Stupefy* e *Protego*.
