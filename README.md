# Duck Shell

Um desktop leve e bonito para o Fedora e o Arch: dock, barra, busca, painéis e configurações próprios, em cima do [KWin](https://invent.kde.org/plasma/kwin). Janelas soltas, tudo visível, com cara de desktop normal.

![Área de trabalho com a dock, a barra e duas janelas](docs/images/desktop.webp)

> **Em construção.** Funciona e é testado em máquinas virtuais com Arch e Fedora 45. Ainda não é recomendado para o computador do dia a dia: veja [o que falta](#o-que-falta).

## O que já faz

<table>
  <tr>
    <td width="50%" valign="top"><img src="docs/images/search.webp" alt="Busca rápida" width="100%"><br><b>Busca rápida</b> acha apps, janelas, arquivos, configurações e ações, e faz conta</td>
    <td width="50%" valign="top"><img src="docs/images/alt-tab.webp" alt="Alt + Tab" width="100%"><br><b>Alt + Tab</b> com miniaturas ao vivo</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><img src="docs/images/preview.webp" alt="Dock" width="100%"><br><b>Dock</b> com miniaturas, arrastar para ordenar, só ícones ou com nomes</td>
    <td width="50%" valign="top"><img src="docs/images/quick.webp" alt="Painel rápido" width="100%"><br><b>Painel rápido</b> de rede, som, luz noturna, tema e teclado</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><img src="docs/images/capture.webp" alt="Print" width="100%"><br><b>Print</b> de um pedaço, de uma janela ou da tela toda</td>
    <td width="50%" valign="top"><img src="docs/images/apps.webp" alt="Tela de apps" width="100%"><br><b>Tela de apps</b> com busca</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><img src="docs/images/settings-dark.webp" alt="Configurações" width="100%"><br><b>Configurações</b> de tela, papel de parede, cores, atalhos e mais</td>
    <td width="50%" valign="top"><img src="docs/images/dark.webp" alt="Tema escuro" width="100%"><br><b>Tema escuro</b> que vale também para os apps</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><img src="docs/images/welcome.webp" alt="Boas-vindas" width="100%"><br><b>Boas-vindas</b> no primeiro uso: idioma, teclado, internet, visual e os apps básicos que faltam, só o que você marcar</td>
    <td width="50%"></td>
  </tr>
</table>

E ainda: arquivos na área de trabalho com ícones em grade, avisos, apps em segundo plano com a memória de cada um, tela de bloqueio, compartilhamento de tela, quatro áreas de trabalho e terminal com Super + Enter.

O Duck Shell não traz apps. Navegador, terminal e arquivos são os que você já tem.

## Leve

Medido em máquina virtual, sem apps abertos: o shell usa de 118 a 130 MB e não gasta processador parado. Os números da sessão inteira e a comparação com outros desktops estão em [docs/testing.md](docs/testing.md).

## Experimentar

Use uma máquina virtual. Se for testar no seu computador, saiba que ele muda ícones, fonte e tema dos apps GTK na sua conta, e isso aparece também no GNOME. Ainda não há um comando para desfazer.

**1. Dependências**

Fedora 45:

```sh
sudo dnf install kwin quickshell kpipewire kf6-kconfig qt6-qtwayland qt6-qtsvg qt6-qtimageformats qt6-qt5compat xorg-x11-server-Xwayland \
  pipewire wireplumber pipewire-pulseaudio NetworkManager bluez upower udisks2 xdg-desktop-portal-gtk libnotify \
  papirus-icon-theme adwaita-cursor-theme rsms-inter-fonts
sudo dnf install cmake gcc-c++ pkgconf wayland-devel qt6-qtbase-devel qt6-qtbase-private-devel qt6-qtdeclarative-devel   # para compilar
```

Arch:

```sh
sudo pacman -S --needed kwin quickshell kpipewire kconfig qt6-wayland qt6-svg qt6-imageformats qt6-5compat xorg-xwayland \
  pipewire wireplumber pipewire-pulse networkmanager bluez upower udisks2 xdg-desktop-portal-gtk libnotify \
  papirus-icon-theme adwaita-cursors inter-font cmake gcc pkgconf
```

Com 2 a 4 GB de memória, ligue também a memória comprimida, que o Fedora já traz ligada. Num teste com 2 GB, sem ela o Firefox foi fechado pelo sistema antes de 15 abas pesadas; com ela, 20 abriram.

```sh
sudo pacman -S --needed zram-generator
printf '[zram0]\nzram-size = min(ram, 8192)\ncompression-algorithm = zstd\n' | sudo tee /etc/systemd/zram-generator.conf   # vale depois de reiniciar
```

**2. Compilar e preparar o bloqueio**

```sh
git clone https://github.com/SrWalkerB/duck-shell.git && cd duck-shell
duck-shell/build.sh            # módulo em C++, sem administrador
duck-shell/install-system.sh   # só para a tela de bloqueio conferir a senha; pede administrador
```

**3. Entrar**

Saia do desktop atual, abra um terminal de texto com Ctrl + Alt + F3, faça login e rode:

```sh
duck-shell/start.sh
```

## Atalhos

| Teclas | O que fazem |
|---|---|
| Super | tela de apps |
| Super + Espaço, ou a lupa da barra | busca rápida |
| Super + Enter | terminal |
| Super + E | arquivos |
| Super + S, Super + N, Super + I | painel rápido, calendário, configurações |
| Print, Shift + Print, Alt + Print | escolher, tela inteira, janela em uso |

Todos podem ser trocados em Configurações → Atalhos.

## O que falta

- visão geral das áreas
- várias telas
- aparecer na tela de login, e um comando que instala e outro que remove tudo

A lista completa, com o que já passou nos testes, está em [docs/features.md](docs/features.md).

## Como é feito

A interface é QML sobre o [Quickshell](https://quickshell.org). Um módulo próprio em C++ fala direto com o KWin: janelas, miniaturas, print, atalhos, resolução e arquivos. Não depende do Plasma.

| Pasta | O que tem |
|---|---|
| `duck-shell/` | o shell |
| `docs/` | [projeto](docs/project.md), [funções](docs/features.md), [arquitetura](docs/architecture.md), [configurações](docs/settings.md), [testes](docs/testing.md), [andamento](docs/progress.md) |
| `mock/` | o protótipo das telas; abra `mock/index.html` no navegador |
| `scripts/` | máquinas virtuais, testes com mouse e teclado, medições |
| `shell/`, `compositors/` | a primeira versão, guardada para comparar |

## Licença e créditos

O código é aberto, sob a [GPL-3.0](LICENSE): dá para usar, mudar e distribuir, mantendo o código aberto.

- Fundos de tela: projeto [gnome-backgrounds](https://gitlab.gnome.org/GNOME/gnome-backgrounds), CC BY-SA 3.0, redimensionados.
- Ícones em `mock/img`: [Papirus](https://github.com/PapirusDevelopmentTeam/papirus-icon-theme), GPL-3.0. As marcas são dos seus donos.
- Protocolos em `duck-shell/module/protocols`: KDE, com a licença escrita em cada arquivo.
