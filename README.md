# NOVA Script Hub

Interface em Luau para Roblox com tema NOVA, atalhos configuráveis e ferramentas de movimento, visualização e câmera.

## Arquivo principal

`NOVA script hub V1.lua` contém a interface e a lógica do projeto em um único arquivo.

## Recursos

- Janela com navegação lateral, tema azul, ciano e violeta e ícone NOVA integrado.
- Atalhos por teclado e pelos botões esquerdo, direito e central do mouse.
- Abertura e fechamento do hub por atalho configurável; padrão: `Insert`.
- Movimento: Fly, Noclip, velocidade, salto e salto infinito.
- Visual: iluminação, neblina, gráficos, campo de visão e crosshair com predefinições.
- ESP com contorno, preenchimento, nomes, distância, vida, boxes, barras de vida e linhas.
- Cores do ESP por amostras ou código hexadecimal.
- Boxes com perspectiva ou tamanho fixo em pixels.
- Mira com modos Toggle e Hold, escolha da parte do corpo e verificação de visibilidade.
- Seleção explícita de jogador para teleporte.
- Preferências de vidro e blur e salvamento de configurações quando o ambiente oferece acesso a arquivos.

## Uso e configuração

O arquivo foi desenvolvido para um ambiente cliente Luau com os serviços do Roblox e as funções de integração utilizadas pelo script. A disponibilidade dessas funções depende do ambiente de execução.

Ao iniciar, blur e transparência do vidro ficam em zero. A crosshair e as alterações de movimento iniciam desligadas. Os controles permitem ativá-las durante o uso.

Clique no ícone de teclado junto ao controle para definir um atalho. `Esc` cancela a captura e `Backspace` remove o atalho, exceto o do hub, que permanece necessário para reabri-lo. Atalhos configurados aparecem em verde.

As configurações são gravadas em `PH_UNIVERSAL/config.json` quando as funções de arquivo estão disponíveis. Esse arquivo local não faz parte do repositório.

Botões laterais M4 e M5 exigem remapeamento para uma tecla fora do Lua, pois a integração nativa utilizada pelo projeto recebe apenas os três botões principais do mouse.

## Verificação

A versão inicial deste repositório passou por análise de sintaxe Lua e testes em simulação das interações, persistência de configurações e cálculos de projeção. Essas verificações não substituem a validação dentro do Roblox. A aparência e a interoperabilidade dependem do cliente e do ambiente de execução.

## Histórico

### V1

Versão inicial do NOVA Script Hub, com a interface NOVA e as ferramentas integradas. Identificadores internos legados foram preservados para manter o comportamento existente.
