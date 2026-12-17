# CRITICAL! · Relatório de validação da Combat Foundation 0.1

**Branch local** `feature/combat-foundation` · **Checkpoint em main** `27219fa061315d6da90ff8049bd05012d3ae8d1e` · **Código testado** `f8d7f6d`

O [guia de combate](COMBAT_FOUNDATION.md) reúne os atalhos, os parâmetros editáveis, as regras para incluir uma arma e os comandos para repetir os testes. O comportamento final do Kuo-toa segue a revisão de movimento em linha reta com ricochetes.

## Revisão posterior de animações e duplas

O gerador passou a reservar e revalidar duas posições por ciclo. O Kuo-toa usa as nove animações azuis e mantém a duração própria da mordida em cada direção. A suíte atualizada passou em 51 verificações. Um teste visual separado no Runner percorreu todos os quadros das nove animações de cada espécie. O restante deste relatório registra a versão original da Combat Foundation 0.1, incluindo os resultados de desempenho daquela versão.

## Auditoria e decisões

A raiz Git era `CRITICAL`, com `main` em `8072cd6`. Havia organização de pastas e metadados do GameMaker, alterações no README e o levantamento anterior. O checkpoint preservou esses 63 arquivos. Não houve push nem merge.

Na versão anterior, a adaga e a explosão de cada míssil sorteavam 1 a 4 diretamente. A direção vertical sempre prevalecia na diagonal, o buffer era de 70 ms e a posição de surgimento ficava sem revalidação durante o aviso. O kobold já tinha personalidades e manobras individuais. O Kuo-toa já definia a direção uma vez e refletia nos limites. A versão anterior compilou e entrou no loop do Runner antes das mudanças.

### Fluxo do combate

- A adaga calcula a interseção com cada corpo, rejeita alvos atrás do jogador e testa paredes até o alvo e o contato. Preserva os quadros laterais 1–5 e verticais 1–4. A largura aumentou 20% em torno do mesmo eixo, mantendo o alcance longitudinal. O painel F4 reutiliza a geometria da adaga.
- A última direção pressionada ainda ativa define a orientação. Em empate no mesmo passo, vence a vertical. O movimento diagonal permanece normalizado. A direção fica travada durante o golpe. Um toque pode ficar pendente por 120 ms e é cancelado por dano ou troca de arma. A assistência automática ficou fora desta versão.
- Após o contato, cada alvo vivo recebe uma resolução independente. O 20 no d20 dobra a quantidade de dados. A adaga passa de 1d4 para 2d4 e a magia de 1d4 + 1 para 2d4 + 1. A própria instância do inimigo aplica o resultado e mantém o recuo. O jogador continua perdendo um coração por acerto aceito.
- O crítico usa número dourado com contorno, entrada curta e faíscas locais. Até cinco posições alternadas por alvo reduzem sobreposição. Preservamos o desenho normal, a câmera, os sprites, os corações e as animações de morte. A versão não inclui texto extra de crítico, tremor, pausa de impacto ou som. Não havia infraestrutura de áudio no projeto.
- O gerador usa a mesma validação no pedido manual e no fim do aviso automático. Um ponto que ficou ocupado é descartado. O gerador tenta de novo após 0,4 s. O limite inicial está desligado.

### Comportamentos finais

**Kuo-toa.** A posição inicial do jogador determina o primeiro vetor, como no checkpoint. A partir daí só as superfícies mudam o rumo. O relógio individual alterna velocidade normal, aceleração, disparada e desaceleração. A antecipação comprime o desenho enquanto ele continua se movendo. Uma parede vertical inverte X, uma horizontal inverte Y e um canto pode inverter ambos. O avanço usa subpassos de até um pixel, com verificação de contato no percurso quando o jogador está ao alcance. Durante a disparada há poeira e poses anteriores com transparência, limitadas a seis amostras. A corrida acompanha a velocidade e a mordida mantém o ritmo original. Dano preserva o recuo e cancela o ciclo rápido. O próximo intervalo começa a contar quando o movimento volta.

**Kobold.** Cada um mantém sua ousadia, vida e velocidades originais. A cada 0,16–0,27 s, uma consulta local identifica aliados, separação e reservas. A coragem usa ousadia, fração de vida, até dois aliados próximos e perda recente do companheiro observado. Dois limiares, 0,46 e 0,57, estabilizam a cautela. Isolado, o kobold pode recuar, circular, observar ou se reagrupar. Após 1,65–2,35 s de pressão, prioriza aproximação na próxima decisão.

No grupo, até dois pressionam diretamente. Os outros disputam oito destinos laterais e traseiros, descartando caminhos e destinos bloqueados. A reserva de flanco dura 0,36 s entre renovações e a de pressão dura 1,15 s. Elas pertencem à instância, expiram e são ignoradas durante dano ou morte. O ataque confirma o limite local ao começar e trava a direção até terminar. As janelas originais de acerto continuam nos quadros 2 para cima e 4 para as demais direções. A lista local é liberada em Clean Up. A navegação continua local e pode exigir ajustes em mapas com obstáculos internos.

## Histórico de implementação

| Commit | Conteúdo |
|---|---|
| `27219fa` | Checkpoint de segurança |
| `fe7078f` | Rolagens, armas, resolução e integração dos acertos |
| `ff490c7` | Feedback de crítico |
| `5ecb12c` | Arena de debug e revalidação de surgimento |
| `23657fe` | Orientação, buffer e tolerância da adaga |
| `ad4b6a0` | Primeira versão do ciclo rápido do Kuo-toa, revisada em `f8d7f6d` |
| `4b320bc` | Coragem, busca e reagrupamento dos kobolds |
| `00e06fd` | Flanqueamento, separação e limite local |
| `e31056f` | Filtragem de candidatos a colisão da magia |
| `76839b4` | Suíte reproduzível para Windows VM |
| `f04cd26` | Reuso da percepção local e espera após disputa por ataque |
| `f8d7f6d` | Movimento DVD, velocidades ajustáveis, rastro e novos testes |

O commit que contém este relatório fecha a documentação. Para listar o histórico completo, inclusive o hash desse commit, execute `git log --oneline --reverse 27219fa..feature/combat-foundation`.

## Arquivos

Os caminhos do jogo abaixo são relativos a `Escopeliguinilson/`.

| Área | Arquivos criados ou alterados |
|---|---|
| Projeto e sala | `Escopeliguinilson.yyp`, `rooms/Room1/Room1.yy` |
| Novos scripts | `scripts/<nome>/<nome>.gml` e `.yy` para `scr_dice`, `scr_weapons`, `scr_damage`, `scr_kuo_behavior`, `scr_kobold_behavior` e `scr_kobold_group` |
| Objeto novo | `objects/obj_combat_debug/` com `obj_combat_debug.yy`, `Create_0.gml`, `Step_1.gml`, `Draw_0.gml` e `Draw_64.gml` |
| Jogador e geração | `Create_0.gml` e `Step_0.gml` em `obj_player` e `obj_kuo_toa_spawner` |
| Acertos | `Create_0.gml` em `obj_enemy` e `obj_magic_bolt`. `Create_0.gml`, `Draw_0.gml` e `Draw_64.gml` em `obj_damage_number` |
| Inimigos | `Create_0.gml` e `Step_0.gml` nos dois filhos de `obj_enemy`. Também `obj_kuo_toa/Draw_0.gml`, `obj_kobold_melee/obj_kobold_melee.yy` e o novo `obj_kobold_melee/CleanUp_0.gml` |
| Raiz do repositório | Novos `tests/CombatFoundation.ps1`, `COMBAT_FOUNDATION.md` e `RELATORIO_COMBATE.md`. Atualizados `README.md` e `RESUMO_PROJETO.md` |

## Testes e medições

**Ambiente** · GameMaker LTS 2026, runtime 2026.1.1.30, Igor e Runner x64 em Windows VM. As versões original e final sem instrumentação entraram no loop do jogo e foram fechadas pelo teste de inicialização, com saída 0. A versão final permaneceu aberta por aproximadamente 16 s. A inspeção estática confirmou 85 recursos, 24 pastas, 494 quadros de sprites, 32 eventos, seis scripts e oito instâncias na sala. Todos os 38 arquivos GML têm registro.

**Suíte reproduzível** · 42 verificações passaram. A suíte injeta comandos de teste em uma cópia temporária, simula entradas e fixa o passo dos controladores em cerca de 16,67 ms. O teste de estresse usa o tempo real do Runner.

- Em 100 mil resoluções com seed de teste, 5.022 foram críticas (5,022%). As verificações incluíram extremos normais e críticos, bônus único, valores individuais, entradas inválidas, erro de mira sem rolagem e consumo único da rolagem forçada.
- Passaram as quatro direções da adaga, alvos fora do eixo, bloqueio atrás e por parede, vários alvos, dois mísseis sobre dois alvos, três reflexões antes do quarto contato, troca de chapéu, cinco mísseis, dano, invulnerabilidade, derrota e ambos os reinícios.
- Passaram a espera independente dos Kuo-toas, antecipação em movimento, trajetória da disparada, canto, cancelamento e velocidade após recuo. Também passaram reagrupamento, perda de aliado, ataque do kobold isolado, flanqueamento e substituição de atacante.
- Ensaios adicionais em cópias temporárias verificaram conjuração em movimento, explosão bloqueada, alternância rápida de direções e contato do Kuo-toa a 600 px/s com passos de 50 ms e uma parede de 2 px. A mordida retirou um coração. Em duas amostras de 552 passos de instância, uma registrou uma coincidência de coordenadas inicial e final em um passo e a repetição registrou zero. Não houve penetração detectada nem parada persistente.
- Capturas do Runner permitiram conferir o dourado dos críticos, a poeira, o rastro e o painel. Uma linha cortada de atalhos foi encurtada. As ações do painel foram verificadas por entradas simuladas. O envio de teclas ao Runner em segundo plano não reproduziu os atalhos físicos de forma confiável.

### Estresse combinado na versão final

O teste repõe projéteis a cada seis passos e usa vida elevada apenas na cópia de teste para manter o número de inimigos. Cada cenário teve seis quadros iniciais descartados e 90 medidos.

| Inimigos | Pico de projéteis | Média por quadro | Maior quadro | Média do Step dos projéteis |
|---:|---:|---:|---:|---:|
| 10 | 3 | 16,66 ms | 16,83 ms | 0,26 ms |
| 25 | 7 | 16,67 ms | 16,77 ms | 0,39 ms |
| 50 | 13 | 16,67 ms | 17,26 ms | 1,01 ms |
| 100 | 25 | 17,59 ms | 28,01 ms | 2,99 ms |

O primeiro perfil revelou uma varredura de todos os inimigos por pixel de cada míssil. Passamos a filtrar os corpos alcançáveis uma vez por avanço e preservamos os subpassos. Num ensaio intermediário com 100 inimigos o custo médio desse Step passou de 31,87 para 2,82 ms. Houve variação entre execuções. A amostra final com 100 inimigos excedeu o orçamento de 16,67 ms de 60 FPS. Esses testes curtos não garantem desempenho sustentado.

## Validação manual e próximos passos

1. Com o jogo em foco, confirme F1–F10, clique esquerdo e teclado numérico. Teste toques perto do fim do golpe, mantenha X pressionado e alterne rapidamente entre a adaga e a magia.
2. Com F4, confira a ponta da adaga nas quatro direções junto às paredes. Compare o ritmo de eliminação com a magia, que combina cinco trajetórias, área e bônus fixo. O equilíbrio entre as duas permanece aberto.
3. Gere três Kuo-toas. Observe se a antecipação é legível, se cada um mantém seu vetor quando o jogador muda de lado e se a poeira não esconde a mordida. Use V para comparar os parâmetros.
4. Teste dois e quatro kobolds junto aos cantos, depois misture as espécies. Avalie separação e legibilidade com vários críticos. Os indicadores de IA podem se sobrepor em grupos densos.
5. A próxima etapa recomendada é medir partidas mais longas e coletar a avaliação dos três desenvolvedores sobre o ritmo, antes de rebalancear armas. A sensação dos controles e a leitura visual em combate prolongado ainda precisam de avaliação humana. YYC, outras plataformas e mapas futuros não foram testados.

## Consultar e retornar ao checkpoint

Com a árvore limpa, a sequência abaixo cria uma branch separada no checkpoint e depois volta à versão nova. As duas referências continuam disponíveis. Se houver alterações locais, preserve-as em um commit próprio antes de trocar de branch.

```powershell
git status --short --branch
git show --stat 27219fa
git diff --stat 27219fa..feature/combat-foundation
git switch -c revisao/pre-combat-01 27219fa
git switch feature/combat-foundation
```

Se a branch de revisão já existir, use `git switch revisao/pre-combat-01`.
