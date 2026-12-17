# CRITICAL

Projeto de jogo em GameMaker.

## Abrir o projeto

Abra [Escopeliguinilson.yyp](Escopeliguinilson/Escopeliguinilson.yyp) no GameMaker. A sala inicial é `Room1`.

Consulte o [guia de combate e da arena de testes](COMBAT_FOUNDATION.md) e o [relatório de validação da versão 0.1](RELATORIO_COMBATE.md).

## Organização

No Asset Browser do GameMaker, os recursos estão agrupados por função.

- **Objects** contém personagens, inimigos, sistema, efeitos e interface.
- **Sprites** reúne animações do jogador, inimigos, magia, itens, cenário, efeitos e interface.
- **Salas** contém as salas do projeto.
- **Scripts** reúne as regras de combate e as decisões dos inimigos.

## Arquivos

A pasta `Escopeliguinilson/` contém o projeto. Os eventos dos objetos ficam em arquivos `.gml` dentro de `objects/`. Os arquivos `.yy` guardam os metadados dos recursos e o `.yyp` reúne as referências do projeto.

As pastas do Asset Browser são virtuais. Os arquivos dos recursos permanecem nas pastas físicas usadas pelo GameMaker.
