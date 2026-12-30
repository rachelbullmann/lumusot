# Spec 005: Progressão de Magias (Desbloqueio Clássico + Evolução para Aulas)

- **Status:** Draft
- **Storages:** `60020–60039` (Feitiços desbloqueados via Grimório/Aula)

## Decisão de Arquitetura (MVP → Pós-MVP)
Para manter o desenvolvimento rápido no Antigravity e entregar um MVP jogável logo:
1. **Fase 1 (MVP — Desbloqueio Clássico por Nível + Grimórios):**
   - Todo jogador nasce com um **feitiço básico de varinha** (ataque à distância) e uma cura leve (*Episkey*).
   - Demais feitiços da Spec 002 são desbloqueados ao atingir o nível mínimo e comprar/aprender com NPC no Beco Diagonal (ou lendo um **Grimório** consumível dropado/comprado).
   - Runas clássicas do Tibia são representadas por **cargas na varinha/grimório** para feitiços mais fortes.

2. **Fase 2 (Pós-MVP — Aulas em Hogwarts):**
   - Sem quebrar o sistema anterior, adicionaremos micro-quests com professores em Hogwarts que liberam feitiços exclusivos ou versões aprimoradas (ex.: *Defesa Contra as Artes das Trevas* → *Expelliarmus*/*Stupefy*; *Feitiços* → *Incendio*/*Glacius*; *Herbologia/Enfermaria* → *Episkey*/*Ferula*).

## Critérios de Aceite (MVP)
- [ ] Jogador novo consegue usar o ataque básico da varinha e *Episkey* imediatamente.
- [ ] Feitiços de nível maior verificam nível mínimo e mana antes de executar.
- [ ] Ler um Grimório registra o feitiço (via storage ou sistema nativo de *learnSpell* da engine) e impede uso duplicado.
- [ ] Estrutura de código preparada para que NPCs de Aula apenas concedam o mesmo desbloqueio futuramente.
