# Fronteira Selvagem

Faroeste em terceira pessoa para Android e Linux, em português do Brasil. Nilo precisa recuperar a escritura da última nascente do Vale da Cinza antes que o xerife venda a água de Pó de Cobre.

[**Baixar o APK**](https://github.com/marcosornelas147-dot/fronteira-selvagem/releases/download/v0.1.0/Fronteira-Selvagem.apk) · [Vídeo em MP4](https://github.com/marcosornelas147-dot/fronteira-selvagem/releases/download/v0.1.0/Gameplay.mp4) · [Todos os downloads](https://github.com/marcosornelas147-dot/fronteira-selvagem/releases/tag/v0.1.0) · [Guia](docs/arquivos/Guia.md) · [Relatório de testes](docs/arquivos/Relatorio-de-testes.md)

![Faísca e Nilo a caminho do moinho. Captura da versão Linux.](docs/capturas/02-cavalo.png)

## Versão 0.1.0

O protótipo tem uma cidade e seus arredores, três montarias, cinco armas, uma campanha de 20 etapas curtas com três desfechos e duas missões secundárias. A arte é estilizada. Há combate, perseguições, caça, pesca, ciclo de dia e noite, acampamento e salvamento.

O APK de desenvolvimento inclui ARM64, ARMv7 e x86_64 para Android 7 ou superior com OpenGL ES 3. A abertura e ações básicas foram observadas em um emulador Android 9 x86_64 a 0,196 FPS. Essa execução ficou lenta demais para jogar em tempo real. Ainda não há medições em celular ARM. A gravação foi feita no Godot em Linux com comandos programados.

## Arquivos do projeto

- [jogo/](jogo/) contém o projeto que gerou os executáveis, os recursos visuais, o áudio e os testes. Abra `jogo/project.godot` no Godot 4.7.2 e pressione F5. Veja as [instruções de reprodução](jogo/README.md) e as [licenças de terceiros](jogo/docs/LICENCAS.md).
- [jogo/UnityURP/](jogo/UnityURP/) é uma adaptação parcial independente. Ainda falta compilar e testar no editor Unity.
- [docs/](docs/) contém o site estático para GitHub Pages. As capturas de 01 a 07 vieram do Linux e as de 08 a 13 vieram do emulador Android.
- [SHA256SUMS.txt](docs/arquivos/SHA256SUMS.txt) permite conferir os arquivos individuais da versão. Para verificar todos, abra a pasta com os arquivos extraídos do pacote completo e execute `sha256sum -c SHA256SUMS.txt` no Linux.
