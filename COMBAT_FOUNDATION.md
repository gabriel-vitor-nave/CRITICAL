# CRITICAL! · Combat Foundation 0.1

## Teste rápido em Room1

Abra `Escopeliguinilson/Escopeliguinilson.yyp` e execute o jogo. Use WASD ou setas, **1** para adaga, **2** para magia e **X** ou clique esquerdo para atacar. Espere o goblin colocar o chapéu antes de conjurar. **R** reinicia a sala.

Para observar dois Kuo-toas, pressione **F1**, **F8**, **F9**, **F3** e **F5**. Ande para longe da trajetória inicial e observe o vetor nas paredes. Use **V** para ajustar a velocidade. Para testar os dois tipos juntos, limpe com **F9** e pressione **B**.

| Com o painel aberto | Ação |
|---|---|
| F1 | Abre ou oculta o painel e os desenhos. Os ajustes continuam ativos ao ocultar. |
| F2 / F3 / B | Cria dois kobolds, dois Kuo-toas ou um de cada, respectivamente. |
| F4 / F5 | Alterna caixas de combate e áreas de explosão ou informações de IA. C indica coragem de 0 a 100 e A conta aliados próximos. |
| F6 | Força 20 no próximo acerto válido, com dados de dano aleatórios. |
| J / K | Força o mínimo ou máximo normal do próximo acerto. |
| L / M | Força o mínimo ou máximo crítico do próximo acerto. |
| F7 / F8 | Alterna invulnerabilidade ou pausa do gerador. |
| F9 | Limpa inimigos e cancela o surgimento pendente. |
| C | Alterna o limite de novos inimigos entre livre, 10, 25, 50 e 100. Preserva instâncias existentes. |
| V, depois O / P | Abre o ajuste da velocidade constante do Kuo-toa e diminui ou aumenta o valor em 10 px/s. |
| F10 | Restaura os ajustes, as rolagens e o gerador. Mantém a sala aberta. |

## Regras de dano

| Equipamento | Normal | Crítico com 20 no d20 |
|---|---|---|
| Adaga | 1d4, de 1 a 4 | 2d4, de 2 a 8 |
| Míssil mágico | 1d4 + 1, de 2 a 5 | 2d4 + 1, de 3 a 9 |

A geometria da adaga e a explosão de cada projétil selecionam os alvos. Só então `combat_player_hit` chama `combat_resolve`. Cada alvo recebe um d20 independente e tem 5% de chance de crítico. A adaga registra cada alvo uma vez por golpe. Mísseis distintos podem acertar o mesmo inimigo. O dano recebido pelo jogador continua em um coração por acerto aceito.

O resultado guarda origem, alvo, equipamento, d20, indicador de crítico, dano e a estrutura `roll` com quantidade, faces, valores, soma, bônus e total. `dice_roll(3, 6, 0, [6, 2, 5])` retorna soma 13. Parâmetros inválidos retornam `undefined`. Os números dourados indicam crítico.

## Onde ajustar

- **Armas** em `scripts/scr_weapons/scr_weapons.gml`. Cada jogador recebe definições novas de `combat_loadout()`. A adaga tem buffer de 120 ms, meia largura lateral de 3 pixels e largura vertical de 9 pixels de sprite.
- **Magia do Peteco**. Os três mísseis saem fora do eixo da mira. Dois passam a −18° e +18° e refletem nas paredes. O terceiro (`wild`) sai a 54° para um lado sorteado e ganha uma nova inclinação a cada ricochete. A graça é errar a mira e poder acertar na volta. O intervalo entre lançamentos é de 0,65 s. Cada míssil viaja a 1.000 px/s, tem raio de explosão de 40 px e termina no quarto contato com a parede.
- **Kuo-toa** em `scripts/scr_kuo_behavior/scr_kuo_behavior.gml`. O valor padrão de `normal_speed` é 280 px/s. A direção é escolhida ao nascer e refletida nas paredes. O movimento tem velocidade constante e é retomado após o recuo. Os ajustes do painel duram só na sala atual.
- **Kobold** em `objects/obj_kobold_melee/Create_0.gml`. Ajuste `sense_radius` (440), `group_radius` (225), `coordination_radius` (320), `spacing` (58), `flank_radius` (118) e `press_limit` (2). Os scripts `scr_kobold_behavior` e `scr_kobold_group` tratam de percepção, coragem, escolha de papel e oito posições temporárias. Os ataques continuam cardeais.
- **Animações do Kuo-toa** em `objects/obj_kuo_toa/Create_0.gml`. As nove animações azuis cobrem espera, corrida e mordida para lateral, cima e baixo. O recuo usa a pose de espera. A mordida mantém a pose de contato e dura o tempo do sprite escolhido. Em diagonais próximas de 45°, a pose acompanha o eixo que ricocheteou.
- **Gerador** em `objects/obj_kuo_toa_spawner/Create_0.gml`. Cada ciclo cria dois inimigos após 9–10 s e 0,25 s de aviso. Cada vaga tem 40% de chance de kobold, gerando 48% de duplas mistas, 36% de dois Kuo-toas e 16% de dois kobolds. Os dois locais devem estar separados e a pelo menos 240 px do jogador. Se um ponto ficar ocupado ou faltar espaço no limite, a dupla inteira espera uma nova tentativa.

## Como adicionar uma arma

1. Acrescente o identificador no fim de `PlayerWeapon` e uma entrada no índice correspondente de `combat_loadout()`. Defina dados, faces, bônus, margem e multiplicador crítico. Use estruturas novas para valores mutáveis da partida.
2. Conecte seleção, poses e janela de ataque no jogador. Reutilize a geometria existente quando servir. Para projéteis, passe o dono e a definição na criação.
3. Chame `combat_player_hit(origem, alvo, definicao, angulo, escala_de_recuo)` somente depois de validar o contato e as paredes. Defina quais contatos podem repetir. `obj_enemy.take_hit` aplica o resultado e aciona os efeitos.
4. Atualize o rótulo e as rolagens controladas do painel caso a arma use outros dados. Teste os extremos, a troca e as interrupções.

## Verificação automática

Na raiz, use PowerShell 7 com o GameMaker LTS 2026 para Windows instalado. O teste compila uma cópia temporária, imprime o caminho dos logs e executa o Runner. Aceita `-Runtime` e `-UserDirectory` se necessário.

```powershell
.\tests\CombatFoundation.ps1
.\tests\CombatFoundation.ps1 -Stress
```
