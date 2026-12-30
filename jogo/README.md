# Fronteira Selvagem · 0.1.0

Uma fatia jogável de faroeste em português do Brasil. Em Pó de Cobre, Nilo tenta sair da vida de fora da lei. Lia, uma tipógrafa, pede que ele recupere um livro com a escritura da última nascente da região. O dono do gado já comprou o xerife e agora quer comprar o silêncio de Nilo.

## Comece pela rua principal

A cidade fica no centro do Vale da Cinza. O norte aponta para o moinho, a mata e o rio. O primeiro objetivo está a cerca de 56 metros do início.

1. Vá até **Faísca**, o cavalo castanho à direita. Toque em **Montar**. As outras montarias pertencem ao estábulo. Tomá-las sem pagar gera uma recompensa pela sua captura.
2. Siga o marcador amarelo até o moinho. Desça a uns 15 metros do vigia. Use o botão de mira, enquadre o alvo e ataque. O livro é recolhido automaticamente. Mantenha a mira perto do adversário e confira se o retículo ficou vermelho.
3. Vá à fogueira ao nordeste do moinho. A decisão sobre o livro afeta a honra e a recompensa. Depois de ler o diálogo, confirme a opção para avançar.
4. Abra o diário pelo minimapa. Selecione uma das duas tarefas secundárias ou volte a acompanhar a campanha. Um toque no mapa maior coloca um destino próprio. Para limpar esse destino, volte a selecionar uma missão.

**Carne para o rancho.** Cace um cervo na mata, aproxime-se da fogueira com uma porção de carne e receba a recompensa. Guarde a carne até a entrega.

**Frete sem dono.** Tome a carroça estacionada perto do hotel e leve-a à frente do estábulo no lado oposto da rua, perto da entrada sul da cidade. A entrega encerra a perseguição. Uma seta no minimapa indica sua orientação. O mapa traça a direção em linha reta.

## Comandos do jogo Godot

| Ação | Tela | Teclado e mouse | Controle mapeado |
|---|---|---|---|
| Andar ou conduzir | Arraste à esquerda | WASD | Analógico esquerdo |
| Girar a câmera | Arraste à direita | Setas ou arraste com botão direito | Analógico direito |
| Alternar corrida | Passo ou Correr | Shift | Clique no analógico esquerdo |
| Interagir, montar e descer | Botão central perto do alvo | E ou Enter | A |
| Alternar mira | Retículo menor | F | LB |
| Atacar | Retículo maior | Clique esquerdo ou espaço | RT ou RB |
| Trocar arma | Arma | Q | Y |
| Recarregar | Recar. | R | X |
| Mapa e missões | Minimapa no lado esquerdo | M | Back |
| Pausa | Duas barras | P ou Esc | Start |
| Navegar e confirmar | Toque na opção | Setas verticais e Enter | Direcional vertical e A |
| Salvar | Pausa, Salvar agora | F5 | Pelo menu |

Na versão Android, use o aparelho na horizontal. O jogo aceita eventos de controle pelo sistema de entrada do Godot. Os testes de controle utilizaram eventos simulados. O pareamento Bluetooth em um aparelho real continua pendente.

### Recursos

O revólver Brasa tem seis disparos, o rifle Andor oito e a escopeta Breu dois. O arco de ipê precisa de uma nova flecha a cada tiro. A faca Lume serve para combate próximo. Há recarga automática ao tentar disparar com o pente vazio, se houver reserva.

Aproxime-se da fachada de uma loja a pé para abrir o serviço. A alfaiataria troca a cor da camisa. O estábulo vende Névoa e Carvão e permite trocar a manta da última montaria. O hotel avança até o amanhecer. Para quitar a recompensa, procure o correio ou o xerife. A cobrança permanece depois que a perseguição termina, salvo quando a missão a cancela.

No acampamento, use duas ervas amarelas para preparar um tônico ou asse uma porção de carne ou peixe. Para pescar, aproxime-se da água a pé. Cada melhoria do abrigo acrescenta uma caixa e fornece munição após o descanso.

O menu de gráficos permite alterar resolução, sombras, visão, vegetação e efeitos. A opção inicial no Android é Médio. Em dispositivos com pouca folga, experimente Baixo. As metas de 30 e 60 FPS são limites configurados que ainda dependem de validação em hardware móvel.

O salvamento em `user://vale_01.json` é local. Há um espaço compartilhado pelo salvamento manual e pelo automático, a cada 24 segundos de simulação, ao terminar missões e ao suspender o aplicativo. São preservados posição, inventário, montarias, capítulo, honra, dinheiro e preferências. Os NPCs e os confrontos em andamento são recriados ao carregar. Desinstalar o aplicativo pode apagar a partida.

## Projeto e reprodução

O APK e o executável Linux são exportações do **Godot 4.7.2**, renderizador de compatibilidade com OpenGL ES 3. A versão Unity URP está separada em `UnityURP/`. Seu README descreve o importador e o que ainda falta testar. Os modelos e materiais foram criados para este projeto. O código não baixa recursos durante o jogo.

| Caminho | Responsabilidade |
|---|---|
| project.godot e Vale.tscn | Inicialização do jogo |
| game.gd | Entrada, movimento, combate, diálogos, IA, transporte, progresso e persistência |
| oficina.gd | Malhas procedurais dos personagens, cavalos, fauna e equipamentos |
| vale.gd | Cidade, terreno, mata, luz, vegetação em setores e rio |
| ceu.gdshader, solo.gdshader, agua.gdshader | Céu, solo e água |
| painel.gd | HUD, comandos por toque, diálogos, mapa e menus |
| roteiro.gd | Títulos, falas, locais e gatilhos da campanha |
| art/ | Texturas, fontes, ícone e efeitos sonoros |
| docs/Dublagem.csv | 34 entradas para gravação em português do Brasil |
| ensaio.gd | Ensaios automatizados e controle da gravação |
| tools/ | Geradores, medição, planilha de voz e ponte para Unity |

Abra o arquivo project.godot no Godot 4.7.2 e pressione F5. Os arquivos de arte necessários já estão incluídos. A primeira importação prepara as texturas. Para usar o terminal na raiz do projeto, execute os comandos abaixo. Os ensaios usam partidas separadas.

```sh
godot --headless --import
godot --headless --fixed-fps 30 -- qa
godot --audio-driver Dummy --disable-vsync -- medir
godot --write-movie gameplay.avi --fixed-fps 15 --disable-vsync -- filme
godot --headless --export-release Linux /caminho/Fronteira.x86_64
godot --headless --export-release Android /caminho/Fronteira.apk
```

A exportação requer os modelos de exportação oficiais da mesma versão. No Android, configure JDK e SDK nas preferências do editor e informe sua própria chave de assinatura em `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `GODOT_ANDROID_KEYSTORE_RELEASE_USER` e `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD`. A chave privada do APK de teste não está no projeto. Compilações locais com outra chave precisam de um identificador distinto se o APK fornecido já estiver instalado. O script de medição externa em Linux requer Python e stdbuf. Os geradores de arte e áudio usam Python, NumPy, SciPy e Pillow. A geração da planilha é opcional e depende apenas da biblioteca padrão.

### Limites desta versão

A área percorrível tem cerca de 314 × 314 metros. Os outros acidentes de relevo formam o horizonte. Os prédios têm fachadas e serviços por interação. A mina tem uma entrada, sem túneis. O jogo usa animação procedural, modelos estilizados e materiais com mapas de relevo. Ainda há interseções de peças de roupa, personagens, vegetação e carroça. Não há física completa dos eixos ou navegação com desvio de obstáculos. A cidade, a faixa de mata e as formações desérticas compartilham a mesma região.

Os capítulos posteriores ao primeiro reutilizam os locais e sistemas existentes. Alguns avançam por proximidade, inclusive o assalto ao banco. Os duelos bloqueiam disparos até o sinal. A pesca é uma ação simples. O clima altera iluminação e sobreposições. A água usa cor e brilho animados. O contato com o solo usa sombras locais aproximadas. O mundo ainda não inclui trens, outras cidades, fazendas funcionais, interiores, grandes florestas, assaltos em várias fases, reflexos completos, oclusão ambiente em tela ou simulação de pelos. Não há vozes gravadas nem trilha musical. Há efeitos de vento, disparos, passos, cascos e recarga.

O Godot usa a licença MIT. As fontes Rye e Oswald são distribuídas com os textos da SIL Open Font License em art/. Consulte também docs/LICENCAS.md.
