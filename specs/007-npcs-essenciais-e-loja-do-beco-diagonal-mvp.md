# Spec 007: NPCs Essenciais e Loja do Beco Diagonal (MVP)

- **Status:** Draft
- **Storages relacionados:** `60001` (Casa escolhida), `60002` (Quest inicial em Londres), `60003` (Acesso liberado ao Expresso de Hogwarts)
- **Convenção:** Os scripts de NPCs devem ficar em `server/.../scripts/tibia_potter/npcs/` com nomes em `snake_case.lua` (usando *RevScriptSys*).

## Lista de NPCs do MVP

| NPC | Localização | Papel / Serviço | Itens / Interações Principais |
| :--- | :--- | :--- | :--- |
| **Olivaras** (`olivaras.lua`) | Beco Diagonal (Londres) | Venda/entrega de varinhas e recarga | Entrega da **Varinha Básica** (primeira vez) e venda de varinhas intermediárias (ex.: *Azevinho*, *Teixo*, *Salgueiro*) + recarga de cargas. |
| **Hagrid** (`hagrid.lua`) | Arredores do Beco Diagonal / Entrada de Hogwarts | Guia da quest inicial | Orienta o jogador novato, entrega suprimentos básicos e libera `storage 60003` (bilhete/acesso ao Expresso). |
| **Madam Malkin** (`madam_malkin.lua`) | Beco Diagonal (Londres) | Capas, uniformes e equipamentos leves | Vende capas/túnicas básicas e variações cosméticas/bônus leves com as cores da casa (`storage 60001`). |
| **Madame Pomfrey / Enfermaria** (`enfermaria.lua`) | Ala Hospitalar (Hogwarts) | Cura e poções | Cura completa de HP/status negativos (com cooldown ou taxa simbólica) e venda de **Poção de Vida**, **Poção de Mana** e **Antídoto**. |
| **Condutor do Expresso** (`condutor_expresso.lua`) | Plataforma 9¾ (Londres) / Estação de Hogsmeade | Transporte Londres ↔ Hogwarts | Verifica `storage 60003` e realiza o teletransporte bidirecional entre Londres e os terrenos de Hogwarts. |

## Fluxo de Diálogos Base

### 1. Olivaras
- **Palavra-chave inicial:** `hi` -> *"Ah, bem-vindo! Estava esperando por você. Diga `varinha` para escolher a sua ou `trade` para ver meu estoque."*
- **Primeira varinha:** Ao dizer `varinha` (se ainda não pegou), entrega a varinha inicial adequada para a casa/nível e registra no progresso da quest inicial (`storage 60002`).
- **Recarga:** Ao dizer `recarregar`, recarrega cargas de uma varinha especial mediante pagamento em Sicles/Galeões.

### 2. Hagrid
- **Palavra-chave inicial:** `hi` -> *"Olá, jovem bruxo! Pronto para começar sua jornada? Diga `bilhete` quando estiver pronto para pegar o trem."*
- **Liberação do Expresso:** Verifica se o jogador já tem casa (`storage 60001 > 0`) e varinha (`storage 60002`). Se sim, marca `storage 60003 = 1` e orienta a falar com o Condutor.

### 3. Madam Malkin
- **Palavra-chave inicial:** `hi` -> *"Túnicas para todas as ocasiões! Diga `trade` para ver nossos mantos ou `capa` para ajustar as cores da sua casa."*
- **Loja:** Capas iniciais, chapéus simples, botas de couro e bolsas (equivalente a *backpack* do Tibia).

### 4. Enfermaria (Madame Pomfrey)
- **Palavra-chave inicial:** `hi` -> *"Cuidado pelos corredores! Se estiver ferido, diga `curar`. Se precisar de suprimentos, diga `trade`."*
- **Serviço de Cura:** Restaura HP para 100% e remove veneno/queimadura (grátis até nível 10; pequena taxa em Sicles após).

### 5. Condutor do Expresso de Hogwarts
- **Palavra-chave inicial:** `hi` -> *"Todos a bordo! Deseja `viajar` para Hogwarts ou retornar a Londres?"*
- **Regra:** Só permite embarcar de Londres para Hogwarts se `storage 60003 == 1`. Do contrário, orienta a falar primeiro com o Hagrid.

## Critérios de Aceite
- [ ] Todos os 5 NPCs carregam sem erros ou warnings no console do servidor.
- [ ] Olivaras entrega apenas uma varinha inicial por personagem.
- [ ] Hagrid bloqueia o bilhete caso o jogador ainda não tenha selecionado casa ou pego a varinha.
- [ ] O Condutor realiza o teletransporte corretamente nas duas direções usando as coordenadas definidas no RME.
- [ ] A Enfermaria cura HP e remove condições negativas (poison/burn) conforme esperado.
