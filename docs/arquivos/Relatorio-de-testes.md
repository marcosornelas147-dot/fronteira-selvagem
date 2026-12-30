# Fronteira Selvagem · Relatório da fatia jogável 0.1.0

**Resultado.** O APK foi instalado e exibiu o jogo 3D no emulador Android 9 x86_64. Um toque mudou a arma, arrastos moveram o personagem e a câmera, e o botão de pausa abriu o menu. A execução no emulador foi lenta demais para jogar em tempo real. O desempenho em celulares ARM permanece desconhecido.

## Pacote entregue

- Godot 4.7.2, renderizador de compatibilidade OpenGL ES 3, interface em português do Brasil.
- Arquivo Fronteira-Selvagem.apk, 105.543.961 bytes, identificador br.fronteira.valedacinza, versão 0.1.0, código 1.
- O manifesto indica API mínima 24 e alvo 36. A inspeção com aapt encontrou bibliotecas arm64-v8a, armeabi-v7a e x86_64. Só a versão x86_64 foi executada. O manifesto não pede permissão de internet.
- Assinatura local de desenvolvimento validada pelo apksigner nos esquemas v2 e v3. APK para teste, sem publicação ou credenciais de loja.
- SHA-256 do APK em hexadecimal

```
b7fd97242c7b64e2049c910844937515ef89fd7c7339763c7caa5a3264e95e89
```

A máquina não possuía editor e licença do Unity ou Unreal Engine. Por isso o jogo principal foi criado e exportado em Godot. O pacote Unity URP é uma base independente em C# para Unity 2022.3.50f1. Ele contém malhas, materiais, um importador de cena, controles e uma adaptação parcial da primeira missão e das duas secundárias. Os dois arquivos C# passaram por verificação de sintaxe com Tree-sitter. O arquivo de geometria foi lido integralmente por um verificador Python, com 1.617 nós, 1.216 malhas e 118 combinações de material. A compilação, a renderização e a exportação no editor Unity continuam sem teste.

## Medições

| Ambiente | Amostra e condição | FPS médio | Tempo até o primeiro quadro da cena | Memória do processo |
|---|---|---:|---:|---:|
| APK Android 9 emulado, 832 × 468 | 22 quadros apresentados em 107,126 s | 0,196 | 360,056 s | 167,6 MiB de PSS em uma medição durante a partida |
| Executável Linux, 1280 × 720 | 60 intervalos após o aquecimento, marcha na rua | 2,633 | 2,146 s | 551,0 MiB de pico de RSS |
| Código-fonte no Godot Linux, 1280 × 720 | Repetição de 60 intervalos com ajuste de encerramento dos testes | 2,482 | 3,563 s | 505,5 MiB de pico de RSS |

**Interpretação.** Todas as execuções usaram renderização por software e dividiram uma máquina de dois núcleos de CPU efetivos. O emulador usou TCG sem KVM, 1.536 MiB de RAM configurada, ANGLE e SwiftShader. O Linux usou Mesa llvmpipe. O processador hospedeiro executou também os serviços de emulação. Nenhum resultado mede o desempenho de uma GPU de celular. As metas de 30 e 60 FPS não foram alcançadas nas execuções observadas. Não há validação de estabilidade em aparelho de 4 GB, consumo de bateria, aquecimento, pareamento Bluetooth ou ABI ARM.

O tempo da tabela começa na inicialização do nó principal e termina no primeiro sinal de fim de desenho do Godot. No Android, a preparação da cena consumiu 246,377 s. O início solicitado por ADB ocorreu às 16:00:01 e o primeiro quadro foi registrado às 16:06:18 no relógio do ambiente, cerca de 377 s no total. O retorno da atividade pelo Android em 8,795 s não representa uma partida pronta. O sistema exibiu uma janela de espera da interface do Android durante a inicialização. Após escolher aguardar, o aplicativo retomou o foco. A sessão foi uma atualização da versão piloto no mesmo emulador.

A medição de FPS no Android usou os tempos de apresentação da superfície do jogo no SurfaceFlinger. Foram excluídos os zeros e os dois quadros da abertura. O cálculo utilizou 21 intervalos entre 22 quadros, com mediana de 4.547,8 ms. O PSS de 171.630 KiB foi obtido com dumpsys meminfo após a abertura da cidade. Ele não inclui toda a memória do emulador ou da GPU hospedeira. O RSS no Linux foi lido por getrusage. Os dois indicadores não são diretamente comparáveis.

No Linux, o executável teve mediana de 378,1 ms por quadro e percentil 95 de 484,7 ms. O contador no fim da amostra indicou 940 chamadas de desenho e 757.197 primitivas. A área densa da cidade, a criação de geometria ao iniciar e a quantidade de chamadas de desenho são as primeiras prioridades para otimização. A taxa fixa do vídeo não foi usada como resultado de desempenho.

## Cobertura executada

| Verificação | Método | Resultado observado |
|---|---|---|
| Mecânicas e campanha | Suíte de 55 verificações no Godot Linux, em modo sem janela | 55 passaram, 0 falharam |
| HUD por toque | 11 verificações com eventos de toque e redesenho em uma janela Linux 1440 × 648, proporção 20:9 | 11 passaram, 0 falharam |
| Android | APK instalado no emulador, ações com ADB e capturas de tela | Cena 3D, troca de revólver para rifle, avanço, giro de câmera, pausa e acesso aos gráficos confirmados |
| Gameplay gravada | Execução Linux com controlador de teste e Movie Maker do Godot | 538 quadros decodificados em H.264 com áudio AAC, duração de 35,87 s |
| Arte e entrega | Verificação das dimensões das texturas, leitura do binário de malhas, inspeção do APK e integridade dos arquivos ZIP | Texturas principais 2048 × 2048, pacote com três ABIs |

Os ensaios exercitaram movimentação, câmera, montaria e desmontagem, resistência, vínculo, roubo de cavalo e carroça, perseguição, dano, recarga, ataque com as cinco armas, comportamento dos NPCs, cervos, caça, pesca, abrigo, clima, relógio, gráficos, salvamento e leitura de estado. Houve um evento simulado de botão Y de controle. O ensaio de interface testou dois dedos simultâneos, disparo, troca de arma, recarga, pausa, gráficos, salvamento e marcação de destino.

A campanha possui 20 etapas com falas e três epílogos. As verificações colocam o jogador perto dos objetivos e preparam condições, como carne no inventário, montaria e posição da escolta. Exercitam os gatilhos, os dois duelos, as escolhas e os finais. Não houve uma campanha manual completa do começo ao fim. O vídeo usa deslocamento contínuo por comandos programados. Na primeira missão ele mostra o combate e a recuperação do livro. A decisão na fogueira foi verificada separadamente. As duas secundárias passaram na suíte. Nem toda essa cobertura foi repetida no Android.

## Problemas encontrados e correções

1. Um método inexistente de interseção de retângulo interrompia a busca de alvos. A checagem agora usa volumes 3D. Os testes de mira e de dano passaram.
2. A honra obtida por ajudar o rancho e escoltar Téo não alterava o desfecho como previsto no ensaio. As ações passaram a recompensar o jogador. Os três epílogos foram alcançados com estados de teste diferentes.
3. O painel de munição sobrepunha parte do relógio no celular. Foi reposicionado e conferido nas novas capturas.
4. A versão piloto apresentou falha de ligação de shader no tradutor OpenGL antigo do emulador. O projeto limita o total de luzes e as luzes por objeto. A rodada final também mudou o renderizador emulado para ANGLE com SwiftShader. O erro não reapareceu. Como os dois fatores mudaram, não foi isolada a causa e a compatibilidade com o tradutor antigo permanece incerta.
5. A saída automática dos testes com áudio em Linux indicou um recurso de vento ainda em uso. O controlador de testes incluído no código-fonte passou a parar o áudio três quadros antes de sair. A repetição terminou sem esse aviso. Esse ajuste do controlador foi posterior aos binários e não altera o caminho de jogo normal. O arquivo de restauração em docs/evidencias permite obter a versão exata de ensaio.gd incluída nos binários.

## O que ainda falta

O mapa tem uma cidade, faixas de vegetação, uma mina externa, uma área seca, um rio e um acampamento. Os prédios funcionam por interação nas fachadas. A planta tem cerca de 314 × 314 m percorríveis. As malhas e animações são procedurais, com visual estilizado. Há interseções de modelos e simplificações na condução e no comportamento dos NPCs. O nível de detalhe, a anatomia, a iluminação e o movimento ainda não atingem o fotorrealismo pedido.

Não há sistema completo de trens, várias cidades e fazendas, interiores exploráveis, assaltos em múltiplas etapas, dublagem, trilha musical ou navegação por estradas. A vegetação é distribuída em setores. O restante do terreno e da cidade é criado na abertura. Há reutilização de efeitos e de personagens em quantidade fixa. Não há streaming integral da região nem pacotes de conteúdo separados.

## Evidências e reprodução

As capturas numeradas de 01 a 07 são da versão Linux. Algumas usam posicionamento de teste e a interface móvel. As de 08 em diante vieram diretamente do emulador Android. O vídeo é uma gravação do motor no Linux em 1280 × 720 a 15 quadros por segundo de simulação, renderizada em cerca de 178 segundos e codificada em MP4. O percurso inclui exploração, cavalo, combate, armas, roubo de carroça, perseguição e devolução. Não é gravação em velocidade real de um aparelho Android.

O código-fonte inclui os registros em docs/evidencias, o guia de execução e a planilha para dublagem. Os testes podem ser repetidos a partir da raiz do projeto com Godot 4.7.2 e os comandos abaixo. O segundo e o terceiro exigem uma sessão gráfica.

```sh
godot --headless --fixed-fps 30 -- qa
godot --resolution 1440x648 --audio-driver Dummy --fixed-fps 15 --script tools/toques.gd
python tools/medir.py
python tools/tempos.py docs/evidencias/frames-jogo.txt
```
