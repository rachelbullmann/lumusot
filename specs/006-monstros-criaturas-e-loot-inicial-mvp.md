# Spec 006: Monstros, Criaturas e Loot Inicial (MVP)

- **Status:** Draft
- **Escopo:** Primeiras 8 criaturas distribuídas entre Londres (início/nível baixo), terrenos de Hogwarts e Floresta Proibida (borda).
- **Convenção:** Os nomes dos arquivos de monstros no servidor (`scripts/tibia_potter/monsters/`) devem seguir `snake_case.lua`.

## Tabela de Criaturas (MVP)

| Criatura | Local no Mapa | Nível Recomendado | HP | XP | Loot / Drops Principais |
| :--- | :--- | :---: | :---: | :---: | :--- |
| **Rato Mágico (Beco)** | Londres (Beco Diagonal / Esgotos) | 1–4 | 25 | 15 | Moedas (Sicles/Nuques), Queijo Mágico, Pó de Rato (quest inicial) |
| **Gnomo de Jardim** | Jardins dos arredores / Hogsmeade | 3–6 | 55 | 35 | Nuques, Raiz de Mandrágora (alquimia), Pequena Bolsa de Ervas |
| **Diabrete da Cornualha** | Pátio de Hogwarts / Torre Leste | 6–10 | 95 | 65 | Sicles, Asa de Diabrete, Poção de Mana Menor, **Grimório: *Expelliarmus*** (raro) |
| **Bicho-Papão** | Porões de Hogwarts / Salas Abandonadas | 8–12 | 150 | 110 | Sicles, Fragmento de Sombra, **Grimório: *Stupefy*** (raro), Anel de Foco |
| **Aranha da Floresta (Acromântula Jovem)** | Borda da Floresta Proibida | 10–15 | 210 | 160 | Galeões (raro), Teia Resistente, Frasco de Veneno, **Grimório: *Diffindo*** |
| **Trasgo da Montanha (Menor)** | Cavernas / Passagem Subterrânea | 14–18 | 420 | 320 | Galeões, Clava de Madeira, Pele Grossa, Poção de Vida Média, **Grimório: *Protego*** |
| **Serpente das Sombras (Falso Basilisco)** | Câmara / Esgoto Profundo de Hogwarts | 16–22 | 380 | 350 | Galeões, Escama Mágica, Presa Venenosa, **Grimório: *Incendio*** / *Glacius* |
| **Dementador Menor (Patrulha)** | Fronteira da Floresta / Lago Negro | 20+ | 650 | 550 | Galeões, Manto Rasgado, Essência de Frio, **Grimório: *Ferula*** (muito raro), Gema da Alma |

## Diretrizes de Balanceamento e Reaproveitamento (MVP)
- **Sprites iniciais:** Para acelerar o teste no OTClient antes da arte definitiva, reaproveitar sprites base do Tibia com ajustes de cor/escala (ex.: *Rat* para Rato Mágico, *Goblin* para Gnomo, *Imp* para Diabrete, *Giant Spider* para Acromântula Jovem, *Troll* para Trasgo, *Serpent Spawn/Cobra* para Serpente das Sombras, *Wraith/Banshee* para Dementador).
- **Queda de Grimórios:** A taxa de drop sugerida para testes iniciais fica entre ~1% e ~3% para manter o valor da compra no Beco Diagonal (Spec 005).
- **Moeda (Adaptação):** Ouro do Tibia mapeado visualmente para **Nuques** (bronze/cobre), **Sicles** (prata) e **Galeões** (ouro).

## Critérios de Aceite
- [ ] Todos os 8 scripts de monstros carregam sem erros ou warnings no console do servidor.
- [ ] Cada criatura é posicionada em suas zonas de spawn correspondentes via RME (`x, y, z`).
- [ ] Drops de Grimórios entregam o item configurável compatível com o sistema de `learnSpell` / storage da Spec 005.
- [ ] Nenhuma criatura de nível alto spawna diretamente em áreas seguras (ex.: Salão Principal, Beco Diagonal central).
