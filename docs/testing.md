# Testes

## Onde testar

| VM | Para quê | Estado |
|---|---|---|
| Arch | referência de velocidade, com Hyprland, e nosso shell no KWin | existe |
| Arch com 2 GB (`arch`) | PC fraco: 2 GB, 4 núcleos, instalado só com a lista do README; para usar à mão | existe |
| Fedora 45 | igual ao PC; é a que decide se vai para o PC | existe |
| PC | teste final, com a placa de vídeo real | só na etapa 6 |

Arch e Fedora têm versões diferentes de Qt, KWin e Quickshell. Anotar a versão junto do resultado quando algo falhar só em uma.

## O que medir

Sempre com a VM recém-ligada, sem apps abertos, mesma memória e mesmos núcleos. Repetir três vezes e usar o valor do meio.

| Medida | Como |
|---|---|
| Memória da sessão, do sistema e CPU parado | `scripts/bench.sh run VM` |
| Uso pesado: apps e até 50 abas em 4 GB | `scripts/bench.sh load VM` |
| Tempo do login até a dock | criar |
| Tempo para abrir menu | criar |
| Quadros perdidos na animação | criar; o número que vale é o do PC |

## Resultados

**Comparação com os outros desktops**, em 2026-12-21, com `scripts/bench.sh`. VM de 4 GB e 8 núcleos, recém-ligada, sem apps, 90 s depois de entrar; valor do meio de três medidas. GNOME e KDE são os completos de cada distro. "Sessão" é tudo que roda na conta da pessoa; "sistema" é o total ocupado.

| Desktop | Fedora: sessão | Fedora: sistema | Arch: sessão | Arch: sistema |
|---|---|---|---|---|
| Duck Shell, antes dos cortes | 339 MB | 779 MB | 369 MB | 679 MB |
| **Duck Shell**, primeiro corte (sem quatro telas do KDE) | 311 MB | 775 MB | 344 MB | 662 MB |
| Duck Shell, segundo corte (alocador do Quickshell) | 312 MB | 773 MB | 340 MB | 658 MB |
| GNOME | 487 MB | 1.103 MB | 462 MB | 761 MB |
| KDE Plasma | 861 MB | 1.496 MB | 608 MB | 893 MB |
| Hyprland com Waybar, swaybg e mako | – | – | 268 MB | 559 MB |

O segundo corte não muda quase nada parado; ele devolve uns 11 MB depois de abrir e fechar painéis (127 para 116 MB).

Processador parado: de 0,0% a 0,1% em todos.

**Uso pesado em 4 GB**, com `scripts/bench.sh load VM`: quatro apps e páginas de teste iguais no Firefox, cada uma com uns 75 MB. Média de duas rodadas. "Reserva" é o que foi para a memória comprimida (Fedora) ou para o arquivo de troca de 512 MB (Arch).

| Desktop | Livre com 20 abas | Livre com 30 | Reserva com 30 | 40 abas | 50 abas |
|---|---|---|---|---|---|
| **Fedora + Duck Shell** | 962 MB | 390 MB | 123 MB | ok | ok |
| Fedora + GNOME | 516 MB | 445 MB | 894 MB | ok | ok |
| Fedora + KDE | 546 MB | 504 MB | 1.488 MB | ok | ok |
| Arch + Hyprland | 953 MB | 560 MB | 0 | ok | Firefox fechado |
| **Arch + Duck Shell** | 1.026 MB | 430 MB | 0 | ok | Firefox fechado |
| Arch + GNOME | 926 MB | 365 MB | 110 MB | fechado em 1 de 2 | Firefox fechado |
| Arch + KDE | 750 MB | 341 MB | 312 MB | fechado em 1 de 2 | Firefox fechado |

O desktop não cresce com mais janelas abertas em nenhum deles; quem enche a memória é o navegador. O tempo parado esperando memória ficou abaixo de 5% em todos. Não mede a fluidez ao trocar de aba nem um processador fraco.

**Arch com 2 GB**, em 2026-12-22, VM `arch`, 4 núcleos, mesmas páginas pesadas; uma rodada de cada. A VM ocupa uns 560 MB logo depois de ligar.

| | Livre parado | Livre com 10 abas | 15 abas | 20 abas | Maior espera por memória |
|---|---|---|---|---|---|
| Como o Arch vem (troca de 512 MB em arquivo) | 1.335 MB | 208 MB | Firefox fechado | – | 6,5% |
| Com memória comprimida (zram) | 1.373 MB | 480 MB | 263 MB | 269 MB | 3,3% |

### Medidas antigas

Memória da sessão sem apps, em 2026-12-21, VM com 8 núcleos e 8 GB. Uma ou duas medidas cada, então servem de ideia, não de prova.

| Sessão | Arch | Fedora | CPU parado |
|---|---|---|---|
| **KWin + Duck Shell** (barra, dock e papel de parede) | 362 MB | 316 MB | 0,1% a 0,3% |
| **KWin + Duck Shell completo** (mais rede, som, avisos, painéis e compartilhamento) | 394 MB | 370 MB | 0,0% a 0,1% |
| **KWin + Duck Shell completo, sem peças do Plasma** | falta | 323 a 334 MB | 0,0% a 0,1% |
| KWin + primeira versão do shell | 310 MB | não roda | 0,0% |
| Hyprland + nosso shell | 334 MB | falta | perto de 0% |
| Hyprland + DMS | 423 a 465 MB | falta | 0,0% a 4,4% |
| KWin + Plasma | 564 a 708 MB | falta | 0,0% |


## Duck Shell nas VMs

    scripts/vm.sh -n fedora start      # abre a VM em janela; o Arch é -n kwin. A tela da VM acompanha o tamanho da janela
    scripts/vm.sh -n fedora use duck   # entra na sessão do Duck Shell
    scripts/duck.sh fedora run         # recarrega depois de editar duck-shell/
    scripts/duck.sh fedora log         # erros do shell
    scripts/shots.sh fedora PASTA      # foto de cada painel

Testes com mouse e teclado de verdade. Fecham apps e mudam ajustes, então rode nas VMs de teste (`kwin` é o Arch, `ftest` é um Fedora separado):

    scripts/test-duck.py ftest         # dock, miniaturas e áreas
    scripts/test-bar.py ftest          # barra, painéis, avisos, som e teclado
    scripts/test-settings.py ftest     # janela de Configurações
    scripts/test-config.py ftest       # resolução, papel de parede, atalhos, busca e áreas
    scripts/test-dock.py ftest         # arrastar, menu, nomes e muitas janelas
    scripts/test-buttons.py ftest      # botões das janelas em ícones ou bolinhas, dos dois lados, e a lupa da barra
    scripts/test-frozen.py ftest x11   # app que parou de responder; repetir com wayland
    scripts/test-usb.py ftest PARTE    # pendrive de mentira: basic, hard, slow ou secret
    scripts/test-push.py ftest         # arrastar para o topo, prévia e cliques com a dock escondida
    scripts/test-max.py ftest          # até onde vai a janela maximizada com cada opção da dock
    scripts/test-tab.py ftest          # Alt + Tab
    scripts/test-search.py ftest       # busca rápida
    scripts/test-shot.py ftest         # print de tela
    scripts/test-desk.py ftest         # arquivos e grade da área de trabalho
    scripts/test-term.py ftest         # terminal; tira e põe o foot e o ptyxis na VM
    scripts/test-files.py ftest        # arrastar entre a área de trabalho e o app Arquivos
    scripts/test-lock.sh ftest PASTA   # bloqueia, erra e acerta a senha
    scripts/test-share.sh ftest PASTA  # compartilha a tela e confere a imagem
    scripts/test-auth.sh ftest PASTA   # pede a senha de administrador, erra, acerta e cancela
    scripts/test-wifi.sh kwin PASTA    # cria uma rede Wi-Fi de mentira; só no Arch. Com "welcome" no fim, conecta pelas boas-vindas
    scripts/test-keyboard.py ftest     # adicionar, arrastar, tirar e usar teclados
    scripts/test-power.py ftest        # apagar a tela, senha na volta e botão de ligar; com "suspend" no fim, também suspende (reinicie a VM depois)
    scripts/test-anim.py ftest         # efeito das janelas e velocidade das animações
    scripts/test-regress.py ftest      # defeitos já corrigidos que não podem voltar
    scripts/test-fluid.py ftest PARTE  # quadros perdidos em cada animação: shell, windows, settings ou welcome; "off" desliga o registro
    scripts/test-welcome.py ftest PARTE  # boas-vindas: steps, ou install, que instala de verdade fotos e vídeos e tira no fim
    scripts/test-lang.py ftest PARTE   # idioma: shell, ou apps, que instala o espanhol no sistema, sai e entra, e desfaz no fim
    scripts/test-vmkeys.py kwin        # o ajudante que solta teclas presas na VM aberta em janela
    scripts/test-words.py              # traduções completas; não usa VM
    scripts/test-safety.py ftest PARTE  # não perder nada nem rodar o que não se conhece: trust, text, copy, leave (sai da sessão) ou lock
    scripts/test-crash.py ftest PARTE  # derruba uma peça e confere se volta: shell, freeze, settings, broken, kwin ou lock

As ajudas dos testes novos ficam em `scripts/duck.py`. Para ver uma animação quadro a quadro, `scripts/film.py SEGUNDOS` roda dentro da VM e devolve um tar com os quadros que mudaram; com `AnimationDurationFactor` alto (em kdeglobals) dá para filmar em câmera lenta. Um teste por vez em cada VM: eles dividem o mesmo mouse.

### Fluidez

O `test-fluid.py` liga o registro de desempenho do próprio KWin e conta, em cada animação, os quadros que faltaram. Ele mede o que a VM desenha. Para a janela da VM não entrar na conta, ligue com `scripts/vm.sh -n ftest headless gpu`, que usa a placa de vídeo sem abrir janela.

Medido em 2026-12-23, com 2 GB e 4 núcleos, numa cópia da VM `arch`:

| Situação do PC | Quadros perdidos |
|---|---|
| Livre, VM em janela | 2% (14 de 781) |
| Livre, painéis, Configurações e boas-vindas | 1% (14 de 1399) |
| Ocupado com outros programas (carga de 13 a 27, em 32 núcleos) | 10 a 33%, com paradas de até 0,1 s |

O número só vale com o PC livre: confira com `uptime` antes de comparar duas versões, e alterne as duas em vez de medir uma de cada vez. Uma melhora que parecia grande sumiu quando medimos assim. Falta repetir no computador de verdade, onde não há o custo da VM.

Memória só do shell depois dessas seis partes, sem apps abertos: 118 MB no Arch e 130 MB no Fedora (Pss), sem gastar processador em 15 s parado.

Religar o KWin quando ele cai custa mais 2 a 3 MB (medido em 2026-12-22).

A VM `fedora` fica só com o shell, sem app nenhum, para ver o que é nosso e o que falta. Para pôr ou tirar os apps de teste: `scripts/test-apps.sh fedora on` ou `off`.

A VM é uma janela dentro do GNOME do PC, e o GNOME não faz parte do Duck Shell. O motor dele (Mutter 51.2) tem um defeito: às vezes para de atualizar a janela quando ela muda de tamanho, e parece que a VM travou, embora ela siga funcionando. Repetindo a troca de tamanho, aconteceu em menos de 130 vezes; por isso o `start` abre a janela pelo X11, que passou de 400 trocas sem congelar.

O preço é que atalhos como Super + Espaço ficam com o PC (no GNOME, ele troca o teclado do PC, e a busca não abre na VM). Para testar atalhos, abra com `scripts/vm.sh -n fedora start keys`: com o mouse na janela, eles vão para a VM. Nesse modo, evite mudar o tamanho da janela. Se congelar, use o `stop` abaixo; nada se perde além do que estava aberto.

Outro efeito disso: quando o GNOME pega um atalho no meio (Super + Espaço, Alt + Tab), o QEMU pode não ver a tecla subir, e ela fica presa dentro da VM. Com Alt e Super presas, o terminal não escreve nada, mas a busca das Configurações aceita as letras (visto em 2026-12-23). Por isso o `start` deixa rodando o `scripts/vm-window.py`, que solta na VM o que o PC já soltou e fecha junto com a janela. No `start keys` ele não roda.

A janela também abre com `vblank_mode=0`. Sem isso, quando ela fica escondida atrás de outra, o GNOME só a atualiza uma vez por segundo, e a VM inteira anda nesse ritmo: um boot de 12 s passou de 3 minutos (visto em 2026-12-22). Mesmo assim, a imagem da VM pode parar enquanto a janela está escondida e volta quando ela reaparece; por isso os testes automáticos rodam com `headless`.

Para sentir um PC fraco: `scripts/vm.sh -n arch start` abre o Arch com 2 GB. Para outro tamanho: `VM_MEM=1536M scripts/vm.sh -n arch start`. Recriar: `scripts/vm.sh -n arch reset`, `headless`, `scripts/vm.sh -n arch ssh 'bash -s' < scripts/provision-arch.sh`, desligar, ligar e rodar o mesmo comando de novo.

Para conectar um pendrive de mentira na VM: `scripts/usb.py fedora plug`. Para arrancar: `scripts/usb.py fedora pull`. O conteúdo fica guardado em `vm/usb/`.

Desligue a VM com `scripts/vm.sh -n fedora stop` ou pelo botão de desligar do shell. Fechar a janela dela é como tirar da tomada: o que acabou de ser instalado pode se perder.

Recriar a VM Fedora: `scripts/vm.sh -n fedora ssh 'bash -s' < scripts/provision-fedora.sh`.

## Usar as VMs

    scripts/vm.sh start            # abre a VM em janela
    scripts/vm.sh use labwc        # troca o compositor: labwc | hyprland | kwin
    scripts/vm.sh stop
    scripts/vm.sh restore hyprland # volta ao snapshot limpo (VM desligada)
    scripts/compare.sh labwc hyprland kwin   # memória + teste do dock + prints em shots/

Usuário e senha da VM: `dev` / `dev`. Depois de editar o shell, rode `scripts/vm.sh use labwc` para recarregar.

- `shell/Theme.qml`: cores, tamanhos e apps fixados
- `shell/{Bar,Dock,Launcher,Workspaces}.qml`: as peças
- `compositors/hyprland/hyprland.lua`: tudo flutuante, minimizar, metades de tela, barra de título
- `compositors/`: config de cada compositor (atalhos, bordas)

Atalhos: Super+Espaço apps, Super+Enter terminal, Super+Q fecha, Super+setas encaixa/maximiza/minimiza, Super+1..4 workspace, Alt+Tab troca de janela. No Hyprland, Super+arrastar move de qualquer ponto.

### Hyprland

A barra de título é o plugin hyprbars, compilado para a versão exata do Hyprland. Depois de atualizar o Hyprland:

    scripts/vm.sh ssh 'bash /mnt/project/scripts/hyprbars.sh'

Apps que desenham a própria barra entram na regra `own-titlebar` e em `has_bar` do `hyprland.lua`.

Recriar do zero: `vm.sh reset`, `vm.sh start`, `vm.sh ssh 'bash -s' < scripts/provision.sh`, reiniciar a VM.

### Comparar lado a lado

Três VMs independentes; `-n` escolhe qual (sem `-n` é a nossa):

| VM | O que roda |
|---|---|
| `main` | Hyprland + nosso shell |
| `dms` | Hyprland + DMS (antigo DankMaterialShell, hoje Dux Modular Shell) |
| `kwin` | KWin + Plasma, layout em `scripts/plasma-layout.js` |

    scripts/vm.sh -n dms start
    scripts/vm.sh -n kwin stop
    scripts/vm.sh -n dms restore pronto   # volta ao estado inicial (VM desligada)

`vm/golden.qcow2` é a base das VMs `dms` e `kwin`: não apague enquanto usar as duas.
