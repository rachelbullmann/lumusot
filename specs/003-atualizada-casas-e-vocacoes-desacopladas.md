# Spec 003 (Atualizada): Casas e Vocações Desacopladas

- **Status:** Draft (Atualizada)
- **Storages:**
  - `60001`: Casa escolhida (`1` = Grifinória, `2` = Sonserina, `3` = Corvinal, `4` = Lufa-Lufa)
  - `60004`: Vocação/Arquétipo de combate (`1` = Guardião/Duelista, `2` = Arquimago/Feiticeiro, `3` = Curandeiro/Herbalista, `4` = Auror/Atirador)

## Mudança de Arquitetura
Para evitar que o jogador seja forçado a escolher uma casa que não ama apenas por causa do estilo de combate (ex.: querer jogar de Paladin/Auror sem ser Sonserina), **Casa** e **Vocação** agora são sistemas independentes.

## 1. Casa (Identidade, RP e Bônus Leve)
Escolhida no **Chapéu Seletor** (`storage 60001`). Define cor da capa, área comum exclusiva em Hogwarts, missões temáticas e uma passiva sutil:
- **Grifinória:** +5% resistência física/mágica ou bônus leve no *Protego*.
- **Corvinal:** +5% regeneração de mana ou leve redução de custo de mana.
- **Lufa-Lufa:** +5% eficiência em curas e poções.
- **Sonserina:** +5% chance de crítico leve ou velocidade de movimento.

## 2. Vocação / Arquétipo Bruxo (Combate e HP/Mana)
Escolhida logo após a seleção da casa (no início ou ao pegar a varinha no Olivaras). Define o ganho por nível e o papel no grupo:
- **Guardião / Duelista (Knight):** +15 HP / +5 Mana. Linha de frente, defesa física e impacto direto.
- **Arquimago / Feiticeiro (Sorcerer):** +5 HP / +30 Mana. Dano mágico alto em área e evolução rápida de Magic Level.
- **Curandeiro / Herbalista (Druid):** +5 HP / +30 Mana. Foco em cura (*Episkey*, *Ferula*), controle de grupo e suporte.
- **Auror / Atirador (Paladin):** +10 HP / +15 Mana. Equilíbrio entre vida/mana, mobilidade e dano preciso em alvo único.
