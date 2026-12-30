# Spec 001: NPC Chapéu Seletor e Atribuição de Casas

- **Status:** Draft
- **Storages:** `60001` (Casa escolhida)

## Objetivo
Permitir que o jogador recém-chegado a Hogwarts escolha ou seja selecionado para uma das 4 casas (Grifinória, Sonserina, Corvinal, Lufa-Lufa) através do NPC/objeto **Chapéu Seletor**.

## Regras de Negócio
1. Se o jogador já tiver `storage 60001 > 0`, o Chapéu Seletor apenas lembra qual é a casa dele e não permite trocar.
2. Caso ainda não tenha casa, inicia um diálogo curto (ou quiz de 2-3 perguntas) para definir a casa.
3. Ao confirmar a casa:
   - Grava o valor em `storage 60001` (`1` = Grifinória, `2` = Sonserina, `3` = Corvinal, `4` = Lufa-Lufa).
   - Aplica efeito visual/mensagem de boas-vindas correspondente à casa.
   - Libera o acesso à área comum da respectiva casa.

## Critérios de Aceite
- [ ] Jogador novo consegue interagir e escolher/receber uma casa.
- [ ] O valor é persistido no banco de dados (não perde ao relogar).
- [ ] Jogador já selecionado não consegue trocar de casa pelo mesmo diálogo.
- [ ] Nenhum erro ou warning no console do servidor ao carregar o script.
