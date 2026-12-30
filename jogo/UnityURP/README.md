# Fronteira Selvagem em Unity URP

Projeto experimental para Unity 2022.3.50f1, Universal Render Pipeline 14.0.11. O editor não estava disponível no ambiente de produção. A estrutura de dados foi validada e o código C# passou pela análise de sintaxe. Compilação, execução, navegação, renderização e geração de APK deste projeto ainda precisam ser verificadas no Unity.

## Abrir

1. Abra a pasta que contém Assets, Packages e ProjectSettings pelo Unity Hub, com suporte de compilação Android instalado. O primeiro carregamento precisa resolver os pacotes do Unity.
2. No menu **Fronteira**, escolha **Criar ou abrir o vale**. A ferramenta gera a cena editável em Assets/ValeGerado/Vale.unity, o renderizador URP, a biblioteca de malhas, os materiais e as referências de cena. A opção preserva a cena já criada.
3. Pressione Play. O script usa o sistema clássico de entrada. Se o editor perguntar, use Input Manager ou Both.
4. Para Android, selecione essa plataforma em Build Settings. **Fronteira > Gerar APK URP** chama o BuildPipeline com IL2CPP e as arquiteturas ARMv7 e ARM64. A saída planejada é Build/FronteiraURP.apk.

## Escopo

O importador reconstrói as malhas originais exportadas do projeto Godot. A cena representa uma fotografia do estado inicial. O terreno, a vegetação e o rio recebem materiais URP aproximados. A vegetação cobre os setores existentes no momento da exportação. O arquivo vale.bytes é um recurso de entrada para o editor. Após gerar e salvar a cena, é possível movê-lo para fora de Resources para evitar inclusão redundante no pacote.

O controlador C# contém movimentação, câmera, ciclo solar, montarias, carroça, cinco armas, perseguição, NPCs, caça, descanso, salvamento e o primeiro conflito sobre o livro das águas, com duas tarefas opcionais. A versão Godot inclui sistemas adicionais, a sequência de capítulos e a interface mais completa. Os arquivos de salvamento e os identificadores dos aplicativos são independentes.

No computador, use WASD, botão direito do mouse para girar, E para ação, Q para trocar arma, R para recarregar, espaço para atacar e Esc para pausar. No celular, arraste na esquerda para andar e no centro para olhar. Há botões de ação à direita.

## Origem dos dados

O pacote independente inclui Assets/Resources/vale.bytes e os recursos de arte. Ao partir do repositório principal sem esses arquivos, execute `bash tools/unity.sh` na raiz com o Godot 4.7.2 após a importação. O verificador `python tools/verifica_ponte.py` requer NumPy. Ele lê vértices, transformações, índices, vínculos entre nós e nomes dos atores. A validação dos dados não substitui um teste no editor.
