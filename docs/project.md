# O projeto

Um shell leve e bonito para usar no Fedora: dock, barra, menus, busca, avisos e configurações nossos, em cima do KWin. Código aberto, GPL-3.0.

**O alvo:** rodar mais leve que o GNOME, com a velocidade de Hyprland + Arch, só que no Fedora e com cara de desktop normal.

## Metas

| O quê | Alvo | Medido até agora |
|---|---|---|
| Computador mínimo | 4 GB de RAM, com navegador e alguns apps abertos sem travar | 30 abas e 4 apps em VM sem fechar nada; falta um computador fraco de verdade |
| Memória da sessão, sem apps | até 400 MB com tudo pronto, sempre abaixo do GNOME | 312 MB no Fedora e 340 MB no Arch; GNOME 487 e 462 MB |
| CPU parado | perto de 0% | 0,0% |
| Abrir menu, painel ou busca | menos de 100 ms | cerca de 30 ms em VM até o primeiro quadro, mais 2 quadros até a tela |
| Animação | sem quadro perdido no monitor do PC | 1 a 2% perdidos em VM com o PC livre; falta medir na placa de vídeo real |
| Do login até a dock aparecer | igual ou mais rápido que o Hyprland | falta medir |

A primeira versão do nosso shell é simples; o número vai subir com as telas novas, e por isso o teto é 400 MB. A comparação completa e o jeito de medir estão em [testing.md](testing.md).

A sensação de rapidez do Hyprland vem mais de resposta imediata, animação curta e nada pesado em segundo plano do que do Arch. Por isso essas três coisas são metas nossas.

## Decisões

| # | Decisão |
|---|---|
| D1 | É um shell, não uma distro. Roda no Fedora e usa os apps que já existem. |
| D2 | Uso pessoal: primeiro VM, depois o PC com Fedora. O GNOME fica instalado para voltar. |
| D3 | Desktop normal: tudo visível, janelas soltas, minimizar. Não copia GNOME, Mac nem Android. |
| D4 | Janela é sempre sólida. Vidro só na barra, dock, menus, avisos e telas do sistema. |
| D5 | Botões da janela à direita, com ícones: minimizar, maximizar, fechar. Dá para trocar por bolinhas e pelo lado esquerdo. |
| D6 | Dock embaixo, visível por padrão; dá para escolher que só apareça com o mouse na borda. Em cima: áreas numeradas à esquerda, relógio no meio, bandeja e controles à direita. |
| D7 | Nenhuma função depende de plugin de terceiros. |
| D8 | Leve: mais que o GNOME e no nível do Hyprland com Arch. Números em "Metas". |
| D9 | Nada anima parado. Toda animação pode ser interrompida e desligada. |
| D10 | Configuração vale na hora, sem botão Aplicar, e pode voltar ao padrão. |
| D11 | Base: KWin cuida das janelas; o nosso shell é feito em Quickshell (QML). Muda só se as investigações de miniatura, bloqueio ou compartilhar tela falharem sem saída. |
| D12 | Todo passo é testado em duas VMs, Arch e Fedora. Só conta como pronto se passar nas duas. |
| D13 | Nome de arquivo e pasta em inglês. O texto dentro continua em português. |
| D14 | **Só entra o KWin e o que ele exige. O resto a gente escreve.** É o que dá controle sobre desempenho e visual. Nada do Plasma, e nenhum app é instalado sem a pessoa marcar. Única exceção por enquanto: a biblioteca `kpipewire`, que desenha as miniaturas. |

## Stack

| Peça | O que faz | No Fedora 45 |
|---|---|---|
| KWin 6.8 | janelas, áreas, vidro, animação de janela, atalhos, telas | nos repositórios |
| Quickshell + QML (Qt 6) | dock, barra, menus, busca, avisos, configurações, ícones da área de trabalho | nos repositórios |
| Nosso módulo em C++ (`duck-shell/module`, 150 KB) | janelas, áreas, imagem ao vivo e compartilhar tela, falando direto com o KWin | vai pronto dentro do projeto; compilado por `scripts/build-module.sh` |
| `kpipewire` | desenha a miniatura na tela | nos repositórios; trocar pela nossa mais tarde |
| PipeWire, NetworkManager, BlueZ, systemd, udisks | som, rede, Bluetooth, sessão, discos | já fazem parte do sistema |

O `mock/` em HTML serve só para desenhar e testar ideias. Nada dele roda no shell de verdade.

## Fora do plano

- App de arquivos, navegador, editor e loja próprios: usamos os do Fedora. No mock eles são de mentira.
- Bateria, touchpad e webcam: o PC não tem.
- Compositor feito do zero.

## Nome

**Duck Shell**, em uso desde 2026-12-21. Para uso pessoal está livre; existem dois projetos pessoais no GitHub com o mesmo nome, também em Quickshell (`henrybley/duckshell` e `DuckTapeMan35/duckShell`). Se um dia for publicado, vale trocar.
