# Arquitetura

Quem faz o quê por baixo. O que cada função precisa entregar está em [features.md](features.md).

Desenho das telas: `mock/index.html`. Apps em segundo plano: `docs/background-apps.png`.

## Base: KWin (escolhido em 2026-12-21)

| Precisamos de | labwc | KWin | Hyprland |
|---|---|---|---|
| Título e minimizar sem plugin | sim | sim | não |
| Animação de janela | não, recusada pelo projeto | sim | sim |
| Vidro (desfoque) | não | sim | sim |
| Nossa dock enxerga as janelas | sim | pela API de scripts | sim |

Wayfire foi avaliado como alternativa e ficou como plano B: traz tudo pronto, mas depende de poucas pessoas, e o Raspberry Pi OS trocou ele pelo labwc em 2024. O KWin continua como recomendação.

Testado no KWin 6.8.4 com o nosso shell, sem Plasma: listar janelas, saber quando minimiza ou volta, focar, fechar, trocar de área e mostrar ícone de bandeja.

**Como a dock vê as janelas:** pelo nosso módulo, em `duck-shell/module`. Ele fala direto com o KWin pelo Wayland, na mesma ligação que o shell já tem aberta.

| Peça do módulo | O que faz |
|---|---|
| `WindowList` | janelas abertas, focar, minimizar, fechar, trocar de área, mostrar a área de trabalho |
| `IdleTimer`, `Power` | há quanto tempo ninguém mexe, apagar as telas, quem pediu para ficar acordado e quem tem algo por salvar |
| `Keyboards` | teclados que o sistema conhece, com nome no idioma do shell |
| `Lang` | idioma do shell e a lista de idiomas |
| `Stream` | imagem ao vivo de uma janela, só enquanto está na tela |
| `Share` | responde quando um navegador ou app de reunião pede a tela |
| `Shot` | print de tela, pedido direto ao KWin; salva, copia e avisa |
| `Files` e `Folder` | arquivos da área de trabalho: ver, criar, renomear, mover, lixeira, copiar e colar; e a busca de arquivos. A cópia em si fica em `copy.cpp` |
| `Shortcuts` | atalhos do shell e troca de qualquer atalho do KWin |
| `Displays` | resolução, Hz e tamanho de tudo |
| `duck-cast` | programinha à parte que pega a imagem compartilhada. Separado porque o KWin esconde do vídeo as janelas de quem pede, e sumiriam a barra, a dock e o fundo |

O módulo vai compilado em `duck-shell/lib`; o PC não precisa de compilador. Depois de mudar o código, rode `duck-shell/build.sh`, ou `scripts/build-module.sh` para compilar na VM do Arch. O resultado serve para Qt 6.12 ou mais novo, nos dois sistemas.

O KWin só libera isso para programas autorizados. A autorização são dois arquivos em `~/.local/share/applications` que o `install.sh` cria: `duck-shell.desktop` e `duck-cast.desktop`.

O KWin decide como tratar cada janela do shell pelo nome (`namespace`): `desktop` no papel de parede, `dock` na barra e na dock, `notification` nos avisos. Com outro nome elas somem junto com as janelas comuns ao mostrar a área de trabalho.

A senha do bloqueio é conferida pelo arquivo `/etc/pam.d/kde`, criado por `duck-shell/install-system.sh`, a única parte que pede administrador. Sem ele o Duck Shell se recusa a bloquear, porque nenhuma senha serviria. No Arch, três senhas erradas travam a conta por dez minutos; é regra do Arch.

A sessão se apresenta aos apps como `Duck`. Ferramentas feitas só para GNOME ou só para KDE não aparecem na tela de apps.

O Alt + Tab é o do próprio KWin, com o nosso desenho em `duck-shell/system/switcher`. O `look.sh` gera uma cópia para cada tema e cor, porque o KWin guarda o desenho na memória e só troca quando o nome muda.

**Idioma:** as frases são escritas em português no código, dentro de `qsTr("…")` no QML e de `say("…")` no C++. As traduções são `duck-shell/lang/en.json` e `es.json`; para outro idioma, basta criar mais um arquivo com os mesmos itens (e, se quiser, um `.sed` para o bloqueio e o Alt + Tab, que rodam dentro do KWin). Frase com um pedaço variável usa `%1`, nunca soma de pedaços. `scripts/test-words.py` acusa frase sem tradução ou fora do `qsTr`. O `start.sh` passa o idioma escolhido aos outros programas, se o sistema tiver as regras dele; o `speak.sh` as instala.

No Fedora, os papéis de parede são `.webp` e `.jxl`. Para abrir os dois: `qt6-qtimageformats` e `kf6-kimageformats`. Sem eles o shell só deixa de listar essas fotos.

O portal do GTK cuida de abrir arquivo, imprimir e avisos dos apps. Ainda sem dono: foto da tela pedida por um app, atalhos globais de apps e controle remoto.

**Regra:** o Duck Shell não instala app nenhum sozinho. Ele só oferece, e só instala o que a pessoa marcar: na tela de boas-vindas, os apps básicos que faltam (`Starter.qml`); e o Ptyxis, quando se pede um terminal e não há nenhum. A instalação roda fora do shell, com `pkexec` e o dnf ou o pacman. A tela de apps mostra o que já existe no computador. Os apps das VMs estão lá só para testar.

## Como a sessão sobe

1. `duck-shell/start.sh` chama o `install.sh`, que copia para a pasta da pessoa o que o sistema precisa achar lá: autorização, bloqueio, moldura, teclas e serviços. Não pede senha de administrador.
2. O `kwin_wayland_wrapper`, que vem junto com o KWin, abre o KWin e o religa se ele cair. O KWin roda `duck-shell/session.sh`, que avisa o systemd que há uma sessão gráfica. Sem isso o compartilhamento de tela não funciona.
3. O systemd sobe o shell (`duck-shell.service`) pelo `system/run.sh` e religa se ele cair.
4. Cada app aberto pela dock ou pelo menu roda separado, no systemd. Por isso reiniciar o shell não fecha nada, e dá para saber a memória de cada um.

### Quando algo cai

| O que houve | Quem percebe | O que acontece |
|---|---|---|
| O shell caiu | systemd | religa em 1 s |
| O shell congelou | systemd: o `Heart` do nosso módulo dá sinal a cada 4 s, e 30 s sem sinal conta como travado | derruba e religa |
| Caiu 3 vezes em 90 s | `system/run.sh` | troca para a última versão boa, guardada quando uma versão passa 60 s no ar |
| Caiu 6 vezes | `system/run.sh` | abre um terminal com ajuda e tenta de novo a cada 10 s |
| `settings.json` estragado | `Store.qml` | volta a cópia `settings.bak.json`. Com o shell aberto, espera 0,7 s e lê de novo, porque quem grava por fora esvazia o arquivo antes de preencher |
| Shell fora do ar | `system/run.sh` | liga o bloqueio por tempo do KWin, um minuto depois do escolhido em Energia; com o shell 60 s no ar, desliga |
| O KWin caiu | `kwin_wayland_wrapper` | religa na mesma sessão, bloqueada se já estava. Os apps abertos fecham |

As quedas ficam guardadas pelo `systemd-coredump`, que já vem no Fedora e no Arch; `problems.sh` lê de lá. O religador próprio do Quickshell fica desligado, para só o systemd cuidar disso.

| Camada | Quem é |
|---|---|
| Sistema, drivers, pacotes | Fedora ou Arch |
| Janelas, animações, bloqueio | KWin |
| Barra, dock, painéis, visual | Duck Shell |
| Calculadora, Arquivos, terminal | programas à parte, que já vêm no Fedora; não são do shell |

## Funções

Estado: **ok** = funcionou em teste; **pronto** = a peça existe, falta ligar; **criar** = trabalho nosso; **investigar** = pode mudar o plano.

| Função | De onde vem | Estado |
|---|---|---|
| Barra de cima, dock, menu, busca | nosso shell | ok nas duas VMs |
| Lista de janelas na dock | nosso módulo | ok nas duas VMs |
| Áreas de trabalho | KWin | ok |
| Título, minimizar, encaixar | KWin; maximizar ao empurrar contra a barra é o nosso `system/push`, e a prévia, `system/outline.qml` | ok; moldura gerada por `scripts/make-frame.py`, um tema para cada estilo de botão e cor |
| Ícones de bandeja | Quickshell | ok |
| Apps sem janela e sem ícone | lista de apps abertos do systemd | ok nas duas VMs |
| Memória por app, encerrar | systemd | ok nas duas VMs |
| Avisos | Quickshell | ok nas duas VMs |
| Som, microfone, volume por app | Quickshell + PipeWire | ok; volume por app falta testar |
| Rede | NetworkManager, pelo `nmcli` | ok; Wi-Fi testado no Arch |
| Bluetooth | Quickshell | pronto, falta um adaptador para testar |
| Música tocando | Quickshell | pronto |
| Pedido de senha de administrador | Quickshell | ok nas duas VMs |
| Idioma do teclado | KWin | ok nas duas VMs |
| Busca rápida no centro (Super + Espaço): apps, janelas, arquivos, contas e ações | nosso shell | ok nas duas VMs |
| Alt + Tab e visão geral com miniatura | recursos do próprio KWin, em QML | Alt + Tab ok nas duas VMs; visão geral por fazer |
| Tela de bloqueio | bloqueio do KWin, com o nosso visual | ok nas duas VMs |
| Compartilhamento de tela | nosso módulo | ok nas duas VMs |
| Captura de tela | nosso módulo, pelo KWin | ok nas duas VMs; vídeo por fazer |
| Histórico do que foi copiado | a definir | investigar |
| Papel de parede | nosso shell | ok nas duas VMs |
| Área de trabalho com arquivos: criar, renomear, copiar, mover, lixeira, ícones em grade | nosso shell, sobre a pasta Desktop de verdade | ok nas duas VMs |
| Miniaturas ao passar o mouse na dock | módulo `org.kde.pipewire` | ok nas duas VMs |
| Botão de mostrar a área de trabalho | nosso módulo | ok nas duas VMs |
| Janela de arquivos | app que já vem no Fedora (Arquivos) | não é do shell |
| Apagar a tela e suspender sozinho | nosso shell conta com o KWin (`IdleTimer`) e apaga por ele (`Power`); o systemd suspende | ok |
| Abrir apps junto com o sistema | systemd | criar |
| Ordem dos ícones da dock | nosso shell | ok nas duas VMs |
| Desinstalar app | Flatpak, dnf no Fedora, pacman no Arch; nosso shell mostra o botão | investigar: são dois caminhos diferentes |
| Montar, ejetar e abrir com senha pendrive e disco externo | udisks, que já vem no sistema; nosso módulo (`Drives`) conversa com ele e o `Disks.qml` decide o que fazer | ok nas duas VMs; falta um pendrive de verdade |
| Luz noturna, telas e resolução | KWin aplica, nosso shell mostra os controles | ok nas duas VMs com uma tela; várias telas por fazer |
| Login | GDM no começo; o nosso depois | adiar |

Configurações: mapa completo em [settings.md](settings.md), comparado com o GNOME.

## Animações

| Momento | Movimento | Tempo | Quem faz |
|---|---|---|---|
| Abrir menu ou painel | cresce do botão e aparece | 180 ms | shell |
| Fechar menu ou painel | some, mais rápido que abrir | 120 ms | shell |
| Mouse na dock | ícone sobe um pouco | 120 ms | shell |
| App abrindo | ícone pulsa até a janela chegar | até abrir | shell |
| Aviso novo | desliza da direita | 220 ms | shell |
| Volume | aparece e some | 150 ms | shell |
| Abrir janela | cresce de 90% e aparece | 200 ms | nosso efeito no KWin |
| Fechar janela | encolhe para 92% e some | 150 ms | nosso efeito no KWin |
| Minimizar e voltar | encolhe até o ícone na dock e volta dele | 250 ms | nosso efeito no KWin |
| Maximizar e encaixar | estica até o lugar | 200 ms | nosso efeito no KWin |
| Trocar de área | desliza para o lado, com mola | ~250 ms | efeito `slide` do KWin |
| Mostrar a área de trabalho | janelas saem pelos cantos | ~300 ms | efeito `windowaperture` do KWin |

Regras: animar só posição, escala e transparência; nada anima parado; dá para interromper no meio. Em Configurações → Aparência → Animações a velocidade vale para tudo: o shell multiplica os seus tempos e o KWin os dele (`AnimationDurationFactor`); "Nenhuma" desliga tudo.

O efeito é um arquivo JavaScript do próprio KWin, sem compilar. O `install.sh` copia para `~/.local/share/kwin/effects/duck-windows` e desliga `scale`, `squash` e `maximize`. Não há troca suave de conteúdo ao maximizar: ela deixava uma barra de título fantasma.

## Telas que ainda faltam desenhar

- Bluetooth, idioma do teclado e música em tela própria
- Histórico do que foi copiado
- Indicador de câmera, microfone e gravação em uso
