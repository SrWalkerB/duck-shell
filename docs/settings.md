# Mapa das configurações

Comparação feita em 2026-12-21 com o GNOME 51.2 instalado no PC (24 seções) e com o GNOME Tweaks.

**Quando** diz a ordem de fazer:

- **1**: precisa existir antes de usar no PC todo dia.
- **2**: entra logo depois.
- **3**: raro. No começo usamos uma ferramenta que já existe.
- **não**: não serve para este PC, ou não faz sentido no nosso shell.

**Quem aplica** é a peça que faz a mudança acontecer. O nosso shell mostra o controle. No Duck Shell só entra na janela o que já funciona: rede, Bluetooth, resolução, Hz, tamanho de tudo, luz noturna, volume e saídas, tema, papel de parede, cor de destaque, animações, estilo e lado dos botões das janelas, estilo, tamanho e esconder da dock, ícones da área de trabalho, quantas áreas, não perturbe, teclados (adicionar, tirar, ordem e qual usar), atalhos, terminal padrão, apagar a tela, suspender, senha ao voltar, botão de ligar, pendrives e a lista de problemas. O resto ainda está só no `mock/`.

## O que o PC tem

Desktop, placa AMD, rede com cabo e Wi-Fi, Bluetooth, um monitor, teclado em inglês internacional e em português. Sem bateria, webcam ou touchpad.

## Conexões

| Configuração | No GNOME | No mock | Quando | Quem aplica |
|---|---|---|---|---|
| Ligar Wi-Fi, escolher rede, senha | sim | Rede | 1 | NetworkManager |
| Modo avião | sim | Rede | 1 | NetworkManager + BlueZ |
| Rede com cabo | sim | Rede | 1 | NetworkManager |
| Redes salvas, rede oculta, código QR | sim | Rede | 2 | NetworkManager |
| IP, DNS, MAC, rede limitada | sim | Rede, Avançado | 2 | NetworkManager |
| VPN | sim | Rede, Avançado | 2 | NetworkManager |
| Ponto de acesso | sim | Rede | 3 | NetworkManager |
| Proxy | sim | Rede, Avançado | 3 | ajuste do sistema |
| Internet de chip (4G/5G) | sim | não | não | sem aparelho |
| Bluetooth: ligar, parear, remover | sim | Bluetooth | 1 | BlueZ |
| Modo do fone (som ou microfone) | em Som | Bluetooth | 2 | PipeWire |
| Bateria de mouse e fone | em Energia | Bluetooth | 2 | UPower |
| Compartilhar arquivos, tela remota, SSH | sim | Compartilhamento | 3 | serviços do sistema |

## Tela e som

| Configuração | No GNOME | No mock | Quando | Quem aplica |
|---|---|---|---|---|
| Resolução, Hz, escala, girar | sim | Telas | 1 | KWin |
| Voltar sozinho se a imagem sumir | sim | Telas | 1 | nosso shell |
| Várias telas: posição, principal, repetir | sim | Telas | 1 | KWin |
| Brilho do monitor | não em monitor externo | Telas | 2 | DDC, depende do monitor |
| Luz noturna, força e horário | sim | Telas | 2 | KWin |
| Sincronia variável e HDR | sim | Telas | 2 | KWin |
| Perfil de cor | sim | Telas | 3 | KWin |
| Calibrar com aparelho | sim | não | não | sem aparelho |
| Volume, saída, entrada, por app | sim | Som | 1 | PipeWire |
| Testar os lados, equilíbrio, passar de 100% | sim | Som | 2 | PipeWire |
| Reduzir ruído do microfone | não | Som | 3 | PipeWire |
| Sons do sistema | sim | Som | 3 | nosso shell |

## Visual

| Configuração | No GNOME | No mock | Quando | Quem aplica |
|---|---|---|---|---|
| Claro, escuro, cor de destaque | sim | Aparência | 1 | nosso shell; avisa os apps pelo portal |
| Papel de parede | sim | Aparência | 1 | nosso shell |
| Letra, tamanho do texto | sim, parte no Tweaks | Aparência | 1 | nosso shell + ajustes de GTK e Qt |
| Ícones e cursor | Tweaks | Aparência | 2 | ajustes de GTK e Qt + KWin |
| Opacidade, vidro, cantos | não | Aparência | 1 | nosso shell + KWin |
| O que aparece na barra | parte | Barra de cima | 1 | nosso shell |
| Dock: estilo, tamanho, esconder, juntar | não | Dock | 1 | nosso shell |
| Miniaturas da dock, botão de mostrar a área de trabalho | não | Dock | 2 | nosso shell + KWin |
| Ícones na área de trabalho | só com extensão | Áreas de trabalho | 1 | nosso shell |
| Animações: velocidade e estilo | só liga e desliga | Aparência | 1, velocidade feita | nosso shell + KWin |

## Uso

| Configuração | No GNOME | No mock | Quando | Quem aplica |
|---|---|---|---|---|
| Lado dos botões da janela | Tweaks | Janelas | 1, feito | KWin e GTK |
| Estilo dos botões | não | Janelas | 1, feito | tema do KWin e do GTK |
| Dois cliques e clique do meio no título | Tweaks | Janelas | 2 | KWin |
| Encaixar na borda, espaço entre janelas | sim, sem o espaço | Janelas | 1 | KWin |
| Foco ao clicar ou ao passar o mouse | Tweaks | Janelas | 2 | KWin |
| Lembrar lugar da janela | não | Janelas | 2 | KWin, a investigar no Wayland |
| Regras por app | não | Janelas | 2 | KWin |
| Quantas áreas, dar a volta, canto ativo | sim, sem dar a volta | Áreas de trabalho | 1 | KWin |
| Áreas por monitor | sim | Áreas de trabalho | 3 | KWin |
| O que aparece na busca, pastas | sim | Busca | 2 | nosso shell |
| Não perturbe, horário, tela cheia | só não perturbe | Avisos | 1 | nosso shell |
| Avisos por app e na tela de bloqueio | sim | Avisos | 1 | nosso shell |
| Tempo e lugar do aviso | não | Avisos | 2 | nosso shell |
| Trocar qualquer atalho, aviso de conflito | sim | Atalhos | 1 | KWin |
| Atalho próprio para um app | sim | Atalhos | 1 | KWin |

## Aparelhos

| Configuração | No GNOME | No mock | Quando | Quem aplica |
|---|---|---|---|---|
| Mouse: velocidade, aceleração, rolagem, canhoto | sim | Mouse | 1 | KWin |
| Colar com o botão do meio | Tweaks | Mouse | 2 | KWin + apps |
| Idiomas do teclado, ordem, tecla de troca | sim | Teclado | 1, feito | KWin |
| Repetição, Num Lock ao iniciar | parte | Teclado | 1 | KWin |
| Caps Lock com outra função, Compose | parte no Tweaks | Teclado | 2 | KWin |
| Touchpad e gestos | sim | aviso em Mouse | não | sem aparelho; fazer se for para notebook |
| Mesa digitalizadora | sim | não | não | sem aparelho |
| Impressoras | sim | Impressoras | 3 | CUPS |
| Pendrive: montar, abrir, ejetar | sim | Discos e pendrives | 1, feito | udisks |
| Espaço em disco, lixeira automática | parte | Discos e pendrives | 2 | nosso shell |

## Apps e sistema

| Configuração | No GNOME | No mock | Quando | Quem aplica |
|---|---|---|---|---|
| Apps padrão | sim | Apps padrão | 1 | padrão do Linux (`xdg-mime`) |
| Permissões e espaço por app | sim | Apps instalados | 2 | Flatpak; app comum não tem essa trava |
| Abrir com o sistema | sim, no Tweaks | Abrir com o sistema | 1 | systemd |
| Reabrir o que estava aberto | sim | Abrir com o sistema | 3 | a investigar |
| Apagar tela, suspender, botão de ligar | sim | Energia | 1, feito | nosso shell + systemd |
| Modo de energia | sim | Energia | 2 | tuned |
| Bateria | sim | aviso em Energia | não | sem bateria |
| Bloqueio automático e espera | sim | Bloqueio e privacidade | 1 | bloqueio do KWin |
| Aviso de microfone e tela em uso | na barra | Bloqueio e privacidade | 1 | PipeWire + nosso shell |
| Localização, câmera, microfone | sim | Bloqueio e privacidade | 2 | portal |
| Histórico de arquivos e do copiado | sim, sem o copiado | Bloqueio e privacidade | 2 | nosso shell |
| Segurança do aparelho, Thunderbolt | sim | não | não | sem uso aqui |
| Foto, nome, senha, login automático | sim | Usuários | 3 | AccountsService |
| Data, fuso, 24 h, começo da semana | sim | Data e hora | 1 | systemd + nosso shell |
| Idioma | sim | Idioma | 1, feito | nosso shell |
| Formatos de data e número | sim | Idioma | 2 | nosso shell |
| Contraste, texto maior, menos movimento | sim | Acessibilidade | 1 | nosso shell |
| Lupa, filtro de cores | sim | Acessibilidade | 3 | KWin |
| Leitor de tela, teclado na tela | sim | Acessibilidade | 3 | Orca e outro app |
| Teclas de aderência e parecidas | sim | Acessibilidade | 3 | KWin |
| Desinstalar app | na loja | Apps instalados | 2 | Flatpak, dnf ou pacman, com senha do sistema |
| Atualizações | abre a loja | Atualizações | 3 | loja do sistema |
| Sobre o PC | sim | Sistema | 2 | leitura do sistema |
| Quedas de programas e registro | app à parte | não | 1, feito | systemd + nosso shell |
| Salvar, carregar e restaurar tudo | não | Sistema | 1 | nosso shell |
| Contas online | sim | não | não | os apps já fazem o próprio login |
| Tempo de uso e pausas | sim | não | 3 | sem peça escolhida |
| Boas-vindas no primeiro uso | sim, app à parte | janela Boas-vindas, com os apps que faltam | 1 | nosso shell |

## Regras

1. Toda configuração vale na hora, sem botão Aplicar. A exceção é resolução: volta sozinha em 15 s se você não confirmar.
2. Toda página que muda algo tem "Voltar ao padrão".
3. Toda configuração aparece na busca das Configurações e na busca rápida.
4. O que o PC não tem (bateria, touchpad) não aparece.
5. As escolhas do shell ficam em um arquivo só, para salvar e levar para outro PC.

## Risco

O painel do GNOME não serve de reserva garantida fora do GNOME. Para o que está como **3**, a ferramenta de apoio ainda precisa ser escolhida e testada na VM.
