# CRITICAL — retrato anterior à Combat Foundation 0.1

> Este levantamento descreve o checkpoint `27219fa`. As regras atuais de dano, direção, geração de inimigos e IA estão no [guia da Combat Foundation](COMBAT_FOUNDATION.md).

## 1. Visão geral

CRITICAL é um projeto de jogo feito no GameMaker, em GML. Pelo código e pelos recursos visuais, a proposta atual é um jogo de ação 2D visto de cima, com pixel art, movimento em quatro direções, combate corpo a corpo e magia. A sala existente funciona como uma arena de teste com inimigos que surgem ao longo do tempo.

O arquivo principal é `Escopeliguinilson/Escopeliguinilson.yyp`. Os eventos dos objetos ficam em `Escopeliguinilson/objects/<objeto>/*.gml`. Os sprites e seus quadros ficam em `Escopeliguinilson/sprites/`. A sala está em `Escopeliguinilson/rooms/Room1/`.

Esta descrição foi feita pela leitura dos arquivos locais. O jogo não foi executado durante o levantamento. Valores abaixo descrevem o código atual e podem depender dos sprites e da execução do GameMaker.

## 2. Organização e arquitetura

- Há 11 objetos, 66 sprites e uma sala registrados no projeto.
- `obj_player` concentra entrada, movimento, estados de combate, vida, animação e desenho do jogador.
- `obj_enemy` é a base de comportamento compartilhado pelos dois tipos de inimigo. Ele fornece vida, reação a dano e desenho de barras. Os filhos executam o comportamento de movimento e ataque em seus próprios eventos.
- `obj_kobold_melee` e `obj_kuo_toa` herdam de `obj_enemy` e chamam `event_inherited()` na criação.
- `obj_kuo_toa_spawner` cria tanto Kuo-toas quanto kobolds, apesar do nome.
- `obj_magic_bolt` controla um projétil e sua trajetória. `obj_magic_burst` desenha o efeito temporário de impacto.
- `obj_damage_number` exibe números de dano e faíscas. `obj_kuo_toa_smoke` é um efeito de fumaça usado em surgimentos e mortes.
- `obj_camera` atualiza a posição da câmera. `obj_collisor` representa obstáculos e limites físicos.
- Não há recursos de scripts separados registrados no projeto. As funções auxiliares são definidas nos eventos de criação dos objetos.
- As pastas do Asset Browser agrupam objetos em personagens, inimigos, sistema, efeitos e interface. Sprites também estão agrupados por uso. São pastas virtuais do GameMaker.

## 3. Sala e configurações

- `Room1` é a única sala e a primeira na ordem de execução.
- A sala mede 1092 × 614 pixels de mundo. A física de sala está desativada.
- A velocidade configurada do jogo é 60 passos por segundo. Boa parte da lógica usa `delta_time` convertido em segundos, limitado a 0,05 s por passo.
- A camada `player`, profundidade 0, contém o jogador em (512, 352), com escala inicial 5×.
- A camada `Instances`, profundidade 100, contém a câmera em (32, 32), quatro colisores e um gerador em (512, 416).
- Os quatro colisores formam a borda da arena. Suas posições e escalas são definidas na sala.
- A camada `Background`, profundidade 200, usa `spr_bg` com repetição horizontal e vertical.
- A visualização está habilitada. A primeira câmera tem área de visão de 1092 × 614 e porta de saída de 1366 × 768.
- Como a área de visão configurada tem o mesmo tamanho da sala, o limite calculado pela câmera deixa pouca ou nenhuma margem para deslocamento nessa configuração. A câmera já contém lógica para acompanhar o jogador em salas maiores.

## 4. Jogador e controles

| Entrada | Comportamento |
|---|---|
| WASD ou setas | Move o jogador nos eixos horizontal e vertical. |
| 1 ou 1 do teclado numérico | Solicita o equipamento corpo a corpo, chamado `Dagger` no código. |
| 2 ou 2 do teclado numérico | Solicita o equipamento de magia, chamado `Magic`. |
| X ou botão esquerdo do mouse | Inicia o ataque do equipamento selecionado. |
| R | Reinicia a sala imediatamente. |

O jogador começa com `Dagger` equipado. A direção do ataque vem da direção em que o personagem está olhando. O clique não aponta para a posição do mouse. Para usar magia, pressione 2, espere a animação do chapéu terminar e pressione X ou clique com o botão esquerdo.

### 4.1 Movimento

- `move_speed` é 405 pixels de mundo por segundo.
- O código lê os quatro sentidos e normaliza a entrada diagonal para manter a velocidade total constante.
- A velocidade atual se aproxima da velocidade desejada com interpolação exponencial. A resposta é 19 ao andar, 32 ao parar e 38 ao inverter a direção.
- Entradas opostas se cancelam. Velocidades residuais pequenas são zeradas para evitar deslizamento prolongado.
- A movimentação é dividida em subpassos de até aproximadamente um pixel. Cada eixo é resolvido separadamente, permitindo deslizar ao longo de paredes.
- `move_collision_step` testa a posição com `obj_collisor` e refina a última fração livre quando encontra uma parede.
- Há limites adicionais calculados a partir do tamanho e da origem do sprite, para manter o personagem dentro da sala.
- O jogador tem quatro valores de direção em `PlayerFacing`. Em diagonais, a direção vertical decide a animação e a orientação do ataque.
- Ao atacar, a direção fica travada até a ação terminar. O código ainda processa deslocamento em grande parte do ataque.

### 4.2 Animações e aparência

- Há sprites de idle, corrida, ataque, giro e morte. As versões laterais são espelhadas para a esquerda.
- O código seleciona sprites com base no movimento, na direção, no ataque e na mudança de direção.
- Ao virar entre direções compatíveis, a animação pode começar em um quadro calculado para preservar a continuidade da pose anterior.
- Pequenas nuvens de poeira são criadas conforme a distância realmente percorrida. Elas alternam os lados dos pés, avançam por quadros e desaparecem gradualmente.
- O desenho desativa temporariamente a filtragem de textura em partes do personagem para preservar a aparência de pixel art.
- O evento de fim de animação encerra ataques e giros e restaura idle ou corrida. Há suporte a encadear um ataque corpo a corpo que tenha sido pressionado perto do fim do anterior.

### 4.3 Troca de equipamento

- `weapon` guarda o equipamento ativo e `requested_weapon` guarda o solicitado.
- `hat_progress` varia de 0 a 1. Ao selecionar magia, uma sequência visual coloca o chapéu. Ao voltar ao equipamento corpo a corpo, a sequência roda no sentido inverso.
- Durante a transição, o movimento é interrompido e o ataque pendente é limpo.
- A troca é concluída quando a animação termina e não há ataque ativo. A solicitação pode ser feita durante um ataque para ser aplicada depois.
- O chapéu é desenhado separadamente em várias poses normais. A direção para cima usa a versão traseira e o desenho acompanha a oscilação da cabeça.

## 5. Combate do jogador

### 5.1 Ataque corpo a corpo

- O equipamento inicial é `PlayerWeapon.Dagger`. O código usa os sprites `spr_player_attack`, `spr_player_attack_down` e `spr_player_attack_up`.
- X ou clique inicia uma animação quando o jogador está livre para atacar.
- Existe um buffer de 70 ms para registrar um toque próximo ao término do ataque anterior.
- A verificação de acerto acontece durante os quadros ativos da animação. O intervalo depende de a pose ser lateral ou vertical.
- A área de acerto é calculada em relação à direção, à escala e ao quadro. O alcance lateral aumenta em quadros mais avançados.
- O código verifica a sobreposição com a área corporal aproximada do inimigo e impede acertos através de `obj_collisor` com um teste de linha.
- Cada inimigo pode receber um acerto por ataque. Os IDs atingidos são armazenados em `attack_hit_targets` e limpos quando um novo ataque começa.
- Cada acerto aplica um valor aleatório de 1 a 4 de dano e chama `take_hit` no inimigo, passando a direção do recuo.
- Não há um valor separado de cooldown para esse ataque. A duração da animação e o estado `attacking` limitam a sequência.

### 5.2 Magia

- A magia é selecionada com 2. Depois da animação de equipar, X ou clique inicia a conjuração.
- `cast_step` escolhe uma animação parada ou em movimento, com variantes para frente, para baixo e para cima. As poses laterais são espelhadas.
- Ao iniciar a conjuração, `magic_cooldown` recebe 0,65 s. O contador diminui a cada passo. O novo lançamento também depende do término do estado de ataque.
- O disparo acontece em um ponto da animação. Uma flag impede que a mesma conjuração libere o conjunto duas vezes.
- Cada conjuração cria cinco instâncias de `obj_magic_bolt`. Os ângulos relativos à direção do jogador são −90°, −18°, 180°, 18° e 90°.
- O conjunto inclui trajetórias laterais e uma trajetória para trás. Os projéteis são criados perto do corpo e avançados inicialmente para alinhar o efeito visual às mãos.
- A verificação inicial evita deixar o ponto de origem do projétil dentro de uma parede.

### 5.3 Comportamento dos projéteis mágicos

- A velocidade configurada é 1000 pixels de mundo por segundo.
- O movimento é amostrado em subpassos de aproximadamente um pixel para detectar obstáculos finos.
- Cada contato com parede aumenta `wall_hits`. O projétil termina no quarto contato.
- Em um ricochete, o código examina os eixos bloqueados e reflete a direção. Alguns lançamentos recebem dispersão angular aleatória nos ricochetes.
- Ao tocar um inimigo, o projétil termina e produz uma explosão pequena. O mesmo efeito de impacto final ocorre ao atingir o limite de paredes.
- O impacto final procura inimigos em um raio de 40 pixels, testa a existência de parede entre o impacto e cada alvo e aplica um sorteio independente de 1 a 4 de dano por alvo.
- O recuo aplicado pela explosão usa multiplicador 0,65 em relação ao recuo básico do inimigo.
- Há faíscas menores nos ricochetes e uma explosão maior no impacto final. O rastro segue a trajetória real, incluindo as curvas.
- O rastro usa células desenhadas em camadas de cor, brilho e partículas. Um brilho residual pode continuar durante a animação da explosão e não causa dano adicional.
- Não há mana ou custo de recurso identificado. O limite principal é o cooldown e o estado de conjuração.

### 5.4 Vida, dano e derrota do jogador

- O jogador começa com 5 corações. Cada acerto aceito remove um coração.
- `take_enemy_hit` ignora novos acertos quando o jogador já está derrotado, em recuo ou sob proteção temporária.
- A proteção dura 0,65 s. O recuo normal dura 0,19 s e percorre até 84 pixels de mundo, respeitando paredes e limites da sala.
- Ao receber dano, o personagem interrompe o ataque, limpa o buffer e tem sua velocidade de movimento zerada.
- O efeito visual de dano inclui um flash branco curto, deformação do sprite e inclinação durante o recuo.
- Quando resta um coração, o código desenha uma vinheta vermelha pulsante na interface.
- Ao perder o último coração, a animação de morte é iniciada. O recuo de derrota dura 0,44 s e tem distância configurada de 108 pixels.
- O desenho simula uma queda com arco e pequeno rebote. Depois do tempo de derrota e da drenagem dos corações, a sala reinicia automaticamente.
- R também reinicia a sala manualmente. O código não mostra uma tela de game over ou sistema de vidas externas à sala.

## 6. Base dos inimigos

`obj_enemy` fornece os recursos compartilhados. Cada filho define `max_health` antes de chamar a criação herdada.

- A vida atual começa em `max_health`. A barra possui uma faixa principal e um rastro que diminui depois do dano.
- `take_hit` reduz a vida, atualiza o texto da barra, cria um número de dano e inicia flash e recuo.
- O recuo tem duração e distância configuráveis por variáveis do inimigo. A posição é atualizada gradualmente e testada contra colisores.
- As propriedades do objeto base em `obj_enemy.yy` definem `knockback_distance = 78` pixels e `knockback_duration = 0.19` s. Os dois inimigos herdam esses valores na configuração atual.
- `enemy_recover` interrompe a ação durante o recuo e devolve o tempo restante do passo após a recuperação.
- Quando a vida chega a zero e o recuo termina, o inimigo cria fumaça e se destrói.
- `enemy_can_move` valida limites da sala e colisão com paredes.
- O desenho comum aplica flash branco, inclinação e deformação de impacto, mantendo a referência visual dos pés.
- O HUD de cada inimigo mostra vida atual e máxima no formato numérico, com barra colorida, faixa de dano recente e sombra nos dígitos.
- A barra é desenhada no espaço da interface a partir da posição no mundo, para manter tamanho legível. Perto das bordas ou dos corações, o código reposiciona o grupo.

## 7. Kobold

### 7.1 Identidade e valores

- `obj_kobold_melee` herda de `obj_enemy`.
- Vida máxima sorteada entre 18 e 23.
- Escala visual inicial 4×.
- Velocidade de perseguição sorteada entre 200 e 280 pixels/s e de patrulha entre 68 e 119 pixels/s.
- Distância de alerta sorteada entre 98 e 150 pixels e distância de ataque entre 68 e 84 pixels.
- Cada kobold recebe uma característica aleatória de ousadia, usada nas decisões e na pausa entre ataques.
- A animação lateral, de cima e de baixo tem tempos próprios. O código usa listas de duração em milissegundos para reproduzir os quadros.

### 7.2 Patrulha e percepção

- O kobold pode começar perseguindo ou patrulhando, por sorteio.
- Na patrulha, escolhe destinos próximos do ponto de nascimento, com raio sorteado entre 55 e 145 pixels, e intercala deslocamentos com pausas.
- A perseguição pode começar quando o jogador entra no alcance de alerta e há linha livre de parede.
- Se o jogador estiver atacando, o alcance de alerta recebe uma margem adicional de 55 pixels.
- A movimentação tenta resolver os eixos separadamente para contornar contatos simples com paredes. Não há sistema de busca de caminho global identificado.

### 7.3 Escolha de comportamento

O enum `KoboldMove` contém `Approach`, `Circle`, `Pause` e `Retreat`.

- `Approach` aproxima o kobold do jogador e busca alinhamento para atacar.
- `Circle` desloca o inimigo em um arco em torno do jogador. O lado é escolhido aleatoriamente.
- `Pause` faz o inimigo aguardar por um intervalo curto.
- `Retreat` abre distância em uma direção oblíqua.
- As decisões duram intervalos sorteados. Após uma manobra, a próxima decisão retorna à aproximação.
- O comportamento considera distância e ousadia. A ousadia altera as probabilidades de manobra e o tempo de espera entre ataques.
- O inimigo olha para o jogador durante as manobras. Ao começar um ataque, a direção fica travada até a animação terminar.

### 7.4 Ataque e reação

- Para iniciar o ataque, o kobold precisa estar em aproximação, dentro da distância sorteada, alinhado transversalmente, com linha livre e cooldown encerrado.
- A verificação de acerto ocorre em um quadro específico da animação. Se o jogador saiu da área ou há uma parede no caminho, o ataque pode falhar.
- O acerto chama `take_enemy_hit` no jogador. O jogador perde um coração se não estiver protegido.
- Após o ataque, o cooldown é sorteado aproximadamente entre 0,45 e 1,1 s, com redução proporcional à ousadia.
- Ao receber dano, o kobold cancela o ataque, volta à pose de espera e retoma a aproximação depois da recuperação.
- A barra de vida é ajustada para ficar acima da pose de ataque voltada para cima.

## 8. Kuo-toa

### 8.1 Identidade e valores

- `obj_kuo_toa` herda de `obj_enemy`.
- Vida máxima sorteada entre 16 e 20.
- Escala inicial 4×.
- Velocidade de carga de 280 pixels/s.
- Usa poses laterais, voltadas para cima e para baixo, com animações de deslocamento e mordida.

### 8.2 Movimento e contato

- Na primeira atualização, o Kuo-toa escolhe uma direção para o jogador. Se não houver jogador, escolhe um ângulo aleatório.
- Depois da primeira direção, mantém o deslocamento até encontrar uma parede. O código não recalcula a mira continuamente.
- Ao bater na parede, reflete o eixo bloqueado. Em cantos pode inverter os dois eixos.
- A movimentação usa subpassos pequenos para detectar colisões.
- O contato com o jogador pode causar dano enquanto o inimigo está se deslocando. Uma linha livre de obstáculos é exigida.
- A mordida visual é acionada durante o contato. A proteção temporária do jogador limita a frequência de dano recebido.
- Ao receber dano, o Kuo-toa usa a recuperação herdada antes de continuar a carga.
- O desenho adiciona uma deformação suave associada à animação de passos.

## 9. Gerador de inimigos

`obj_kuo_toa_spawner` controla o surgimento dos dois tipos de inimigo.

- O intervalo normal entre surgimentos é sorteado entre 9 e 10 segundos.
- A chance configurada de gerar kobold é 40%. Os demais sorteios geram Kuo-toa.
- O local precisa estar a pelo menos 240 pixels do jogador, dentro da sala e livre de paredes e inimigos existentes.
- O gerador tenta até 48 posições aleatórias quando procura um lugar.
- Ao encontrar uma posição, cria fumaça de aviso e espera 0,25 s antes de criar o inimigo naquele ponto.
- Se não houver posição válida, tenta novamente após 0,4 s.
- A escala dos dois tipos é configurada no gerador. O inimigo surge na camada do gerador.
- O lugar é validado antes do aviso. No momento da criação, o código usa a posição reservada sem fazer uma nova validação.
- Não há limite global de quantidade de inimigos identificado no gerador.

## 10. Colisão, câmera e desenho

### Colisores

`obj_collisor` usa `spr_collisor` e não tem eventos GML próprios. Outros objetos consultam esse tipo para impedir movimento, bloquear verificações de acerto e detectar impactos de magia. Na sala atual, quatro instâncias formam os limites da arena.

### Câmera

`obj_camera` procura uma instância de `obj_player` quando o alvo atual deixa de existir. O foco usa um deslocamento vertical de 24 pixels e a interpolação tem taxa 8. A primeira atualização encaixa a câmera no alvo, e as seguintes suavizam a posição. O resultado é limitado às dimensões da sala e arredondado apenas ao posicionar a visualização.

### Interface e efeitos

- O HUD do jogador é desenhado em `Draw GUI`, com até cinco corações e animação de esvaziamento ao perder vida.
- Os corações vivos apresentam uma oscilação vertical discreta.
- `obj_damage_number` dura 0,66 s. O número sobe, deriva lateralmente e desaparece. O desenho tenta evitar sobreposição com o HUD e as bordas.
- Esse objeto também pode desenhar faíscas no ponto original do impacto por 0,12 s quando recebe uma direção de impacto.
- `obj_magic_burst` se destrói ao terminar sua animação. Pode desenhar o rastro residual da magia enquanto desaparece.
- `obj_kuo_toa_smoke` usa o sprite de fumaça e se destrói ao fim da animação. É usado tanto no aviso de surgimento quanto na morte de inimigos.

## 11. Recursos visuais disponíveis

Os sprites estão separados por família no Asset Browser. O projeto contém:

- `spr_player_*` para idle, corrida, giro, ataque e morte do jogador, com variantes direcionais.
- `spr_greatsword_*` para idle, corrida e ataque em direções diferentes. Esses recursos estão importados, mas o código atual do jogador usa os sprites `spr_player_*` para o ataque corpo a corpo.
- `spr_kobold_melee_*` para poses e ataques do kobold.
- `spr_kuo_*`, `spr_kuo_toa` e `spr_kuo_toa_smoke` para o Kuo-toa e seus efeitos. Há também `spr_kuotoa` importado.
- `spr_magic_*` para equipar, conjurar, conjurar em movimento, chapéu, brilho e explosão.
- `spr_heart_ui` e `spr_heart_drain` para o HUD de vida.
- `spr_pixel_hp`, `spr_pixel_damage` e `spr_digit_shadow` para números e sombras.
- `spr_lemon_milk_*` com variações de dano, vida e sobrepeso. Existem como sprites; não foi encontrado sistema de itens que os utilize.
- `spr_step_dust`, `spr_bg` e `spr_collisor` para poeira, fundo e colisão.

## 12. O que já existe e o que ainda não aparece no código

Existe uma base de arena jogável com movimentação, colisão, dois modos de combate, dois tipos de inimigo, surgimento periódico, vida, recuo, derrota, reinício e efeitos visuais.

Não foram identificados sistemas implementados de inventário, coleta de itens, experiência, níveis, árvores de habilidades, seleção de fases, missões, diálogos, economia, salvamento, menus ou áudio de jogo. Também não foi identificado uso ativo dos sprites de itens e da família `spr_greatsword_*` no controlador atual do jogador.

Essas ausências descrevem os arquivos examinados. Não há uma decisão de design registrada aqui sobre quais desses sistemas devem existir no produto final.

## 13. Mapa dos eventos para consultar o código

| Objeto | Eventos principais |
|---|---|
| `obj_player` | Create inicializa estado e funções. Step processa entrada, movimento, equipamento e combate. Draw desenha personagem e efeitos. Draw GUI desenha corações e vinheta. Animation End encerra ações. |
| `obj_enemy` | Create define vida, recuperação e funções de dano e desenho. Draw GUI exibe a barra e os números. |
| `obj_kobold_melee` | Create define atributos, poses e decisões. Step executa patrulha, perseguição e ataque. Draw renderiza a pose. |
| `obj_kuo_toa` | Create define velocidade e direção de carga. Step move, reflete e verifica contato. Draw renderiza a pose. |
| `obj_kuo_toa_spawner` | Create configura intervalos e validação. Step escolhe posições e cria inimigos. |
| `obj_magic_bolt` | Create define trajetória, ricochetes e impacto. Step avança o projétil. Draw desenha o rastro. |
| `obj_magic_burst` | Draw desenha impacto e brilho residual. Animation End destrói o efeito. |
| `obj_damage_number` | Create configura duração. Step envelhece o efeito. Draw e Draw GUI exibem faíscas e números. |
| `obj_kuo_toa_smoke` | Animation End destrói a fumaça. |
| `obj_camera` | Create configura a câmera. End Step atualiza a posição. |
| `obj_collisor` | Sprite de colisão sem eventos próprios. |

## 14. Contexto para discussão de design

O projeto já investiu bastante em sensação de movimento, leitura de animações, reação a impactos e efeitos de pixel art. A magia usa trajetórias múltiplas com ricochetes e os inimigos possuem comportamentos distintos. A estrutura atual permite testar decisões de combate em uma arena pequena.

Para pensar na evolução do jogo, considere a identidade que pode nascer desses sistemas, a variedade de situações de combate, o papel de cada inimigo e a menor expansão que permita avaliar uma partida completa. O gênero final, a narrativa, a duração pretendida, a plataforma principal e o escopo de produção ainda não foram definidos nos arquivos examinados.

Perguntas úteis para o próximo planejamento

1. Qual é a fantasia central do jogador e qual ação deve ser divertida de repetir?
2. Como fazer corpo a corpo e magia terem funções diferentes ao longo de uma partida?
3. Que combinações de inimigos criam decisões interessantes com poucos recursos novos?
4. Qual objetivo de uma sala ou sequência de salas pode formar uma partida curta e completa?
5. Qual próximo protótipo oferece a melhor evidência de que a direção escolhida funciona?

## 15. Detalhes de implementação e parâmetros

### Entradas e estados do jogador

O jogador guarda a direção em `facing`, o ataque em `attacking` e o equipamento em `weapon`. O estado de transição do chapéu usa `requested_weapon` e `hat_progress`. O sistema de conjuração usa `cast_elapsed`, `cast_released` e `magic_cooldown`. O sistema corpo a corpo usa `attack_buffer` e `attack_hit_targets`.

O movimento é calculado antes da lógica normal de ataque. A velocidade desejada é suavizada e depois convertida em deslocamento usando o tempo do passo. A distância efetiva percorrida alimenta a poeira dos pés. Se há recuo ou derrota, o fluxo normal de entrada é interrompido. A animação de equipar também interrompe o fluxo de movimento enquanto está em andamento.

O ataque corpo a corpo usa os quadros 1 a 5 na lateral e 1 a 4 nas direções verticais para verificar acertos. O código considera a posição do inimigo, a orientação atual e os limites aproximados do corpo. O ataque lateral amplia seu alcance visual e lógico nos quadros finais. O buffer é de 70 ms e só recebe um novo toque quando o equipamento solicitado corresponde ao ativo.

A conjuração avança manualmente o tempo em quadros com a velocidade do sprite. A liberação dos projéteis ocorre ao atingir o quadro 3, ou o último quadro disponível se a animação for menor. O movimento durante a conjuração escolhe uma família própria de sprites. O clique esquerdo e X são eventos de pressionar, portanto manter o botão apertado não dispara automaticamente pelo código atual.

Os sprites laterais do jogador incluem `spr_player_idle` com 14 quadros a 7 quadros/s, `spr_player_run` com 8 quadros a 16 quadros/s e `spr_player_attack` com 7 quadros a 22 quadros/s. A pose lateral de conjuração tem 6 quadros a 18 quadros/s. O sprite `spr_player_death` possui um quadro. O arco de queda e o rebote são produzidos pelo código de desenho.

### Valores de referência

| Sistema | Valor atual | Onde consultar |
|---|---|---|
| Velocidade do jogador | 405 px/s | `obj_player/Create_0.gml` |
| Vida do jogador | 5 corações | `obj_player/Create_0.gml` |
| Proteção após dano | 0,65 s | `hit_protection_duration` |
| Recuo normal do jogador | 84 px em 0,19 s | `hit_knockback_*` |
| Recuo de derrota | 108 px em 0,44 s | `defeat_knockback_*` |
| Cooldown da magia | 0,65 s | `cast_step` |
| Projéteis por conjuração | 5 | `_spread` em `cast_step` |
| Velocidade do projétil | 1000 px/s | `obj_magic_bolt/Create_0.gml` |
| Limite de contatos com parede | 4 | `wall_limit` |
| Raio do impacto final | 40 px | `spark` em `obj_magic_bolt` |
| Dano por acerto do jogador | 1 a 4 | `attack_check_hits` e `spark` |
| Vida do kobold | 18 a 23 | `obj_kobold_melee/Create_0.gml` |
| Vida do Kuo-toa | 16 a 20 | `obj_kuo_toa/Create_0.gml` |
| Recuo padrão de inimigo | 78 px em 0,19 s | `obj_enemy.yy` |
| Velocidade do Kuo-toa | 280 px/s | `charge_speed` |
| Intervalo do gerador | 9 a 10 s, mais aviso de 0,25 s | `obj_kuo_toa_spawner/Create_0.gml` |

### Estados e decisões do kobold

O kobold sorteia uma ousadia entre 0 e 1 ao nascer. Essa característica permanece durante sua existência. Velocidades, alcance de alerta e alcance de ataque também são sorteados por indivíduo. O resultado é uma população com ritmos diferentes.

Em patrulha, ele escolhe pontos próximos da posição inicial e espera entre decisões. Depois de perceber o jogador com linha livre, o sinal `pursuing` fica ativo. No código atual não há uma regra explícita para abandonar a perseguição por distância. Os movimentos táticos são escolhidos por tempo e distância. A aproximação volta a ser escolhida após uma manobra.

Na aproximação, o inimigo alinha sua posição com o jogador para iniciar o ataque. O evento de acerto compara o deslocamento longitudinal e transversal em relação à direção travada. A animação usa durações de quadro próprias, em milissegundos. A pose voltada para cima usa uma sequência de tempos diferente. Após o fim, o cooldown é sorteado e reduzido em até 0,18 s conforme a ousadia.

### Estados e decisões do Kuo-toa

O Kuo-toa não usa a mesma máquina de decisões do kobold. Sua direção inicial aponta para a posição do jogador naquele momento. A partir daí, a velocidade segue uma direção constante até uma colisão. O ricochete pode inverter um eixo ou ambos em um canto. Assim, o jogador pode sair da trajetória depois da carga inicial.

A verificação de contato usa um retângulo corporal aproximado e testa uma linha livre de paredes. A mordida é uma animação temporária. Se o jogador estiver protegido após um acerto anterior, a função de dano dele ignora o novo contato.

### Limites do levantamento

Os arquivos permitem descrever as regras programadas. O equilíbrio real, a legibilidade visual, eventuais erros de execução e a sensação dos controles ainda precisam ser avaliados jogando. Os valores em pixels são unidades do mundo do GameMaker e variam visualmente com a escala e a câmera.
