# Features

O que o shell faz, em que pé está e quando conta como pronto. Por que e com o quê: [project.md](project.md). O que está sendo feito agora: [progress.md](progress.md).

## Como usar

1. Ideia nova entra aqui primeiro, com um número. O número não muda nem é reaproveitado.
2. Vai para o mock. Você testa e aprova.
3. É implementada e testada nas VMs Arch e Fedora.
4. Você usa e aprova. Aí vai para o PC.
5. Mudou de ideia? Corrige a linha aqui antes de mudar o código.

| Coluna | Valores |
|---|---|
| **Mock** | pronto = funciona no protótipo · parte = falta algo · não = nem começou |
| **Você** | sim = aprovado, ou feito como você pediu · ver = falta você testar e dizer |
| **Arch** e **Fedora** | não = nem começou · testar = pode mudar o plano, investigar antes · base = já existe no KWin ou Quickshell, falta ligar · fazendo · pronto = todos os itens passaram |
| **Ordem** | 1 = precisa para usar todo dia · 2 = logo depois · 3 = um dia |

## Resumo

| # | Feature | Mock | Você | Arch | Fedora | Ordem |
|---|---|---|---|---|---|---|
| F01 | [Dock](#f01-dock) | pronto | sim | fazendo | fazendo | 1 |
| F02 | [Miniaturas na dock](#f02-miniaturas-na-dock) | pronto | ver | fazendo | fazendo | 2 |
| F03 | [Mostrar a área de trabalho](#f03-mostrar-a-área-de-trabalho) | pronto | ver | fazendo | fazendo | 2 |
| F04 | [Barra de cima](#f04-barra-de-cima) | pronto | sim | fazendo | fazendo | 1 |
| F05 | [Janelas](#f05-janelas) | pronto | sim | fazendo | fazendo | 1 |
| F06 | [Áreas de trabalho](#f06-áreas-de-trabalho) | parte | ver | fazendo | fazendo | 1 |
| F07 | [Alt + Tab](#f07-alt--tab) | pronto | ver | pronto | pronto | 1 |
| F08 | [Tela de apps](#f08-tela-de-apps) | pronto | ver | fazendo | fazendo | 1 |
| F09 | [Busca rápida](#f09-busca-rápida) | pronto | ver | pronto | pronto | 1 |
| F10 | [Arquivos na área de trabalho](#f10-arquivos-na-área-de-trabalho) | pronto | ver | pronto | pronto | 1 |
| F11 | [Ícones em grade](#f11-ícones-em-grade) | pronto | ver | pronto | pronto | 1 |
| F12 | [Painel rápido](#f12-painel-rápido) | pronto | ver | fazendo | fazendo | 1 |
| F13 | [Avisos](#f13-avisos) | pronto | ver | fazendo | fazendo | 1 |
| F14 | [Apps em segundo plano](#f14-apps-em-segundo-plano) | pronto | ver | fazendo | fazendo | 1 |
| F15 | [Captura de tela](#f15-captura-de-tela) | pronto | ver | fazendo | fazendo | 1 |
| F16 | [Bloqueio e desligar](#f16-bloqueio-e-desligar) | pronto | ver | fazendo | fazendo | 1 |
| F17 | [Configurações](#f17-configurações) | pronto | ver | fazendo | fazendo | 1 |
| F18 | [Boas-vindas](#f18-boas-vindas) | pronto | ver | pronto | pronto | 2 |
| F19 | [Animações](#f19-animações) | pronto | sim | pronto | pronto | 1 |
| F20 | [Pendrive e discos](#f20-pendrive-e-discos) | parte | ver | fazendo | fazendo | 1 |
| F21 | [Histórico do que foi copiado](#f21-histórico-do-que-foi-copiado) | não | ver | testar | testar | 2 |
| F22 | [Compartilhar tela](#f22-compartilhar-tela) | não | ver | fazendo | fazendo | 1 |
| F23 | [Tela de login](#f23-tela-de-login) | não | ver | não | não | 3 |
| F24 | [Desinstalar apps](#f24-desinstalar-apps) | pronto | ver | testar | testar | 2 |
| F25 | [Terminal](#f25-terminal) | não | ver | pronto | pronto | 1 |
| F26 | [Energia](#f26-energia) | não | ver | fazendo | fazendo | 1 |
| F27 | [Quedas e registro](#f27-quedas-e-registro) | não | ver | fazendo | fazendo | 1 |
| F28 | [Idioma](#f28-idioma) | não | ver | pronto | pronto | 1 |

**Falta no mock:** levar uma janela para outra área (F06), aviso e atalho ao conectar um pendrive (F20), e F21, F22, F23, F25, F26 e F27 inteiras.

## Pronto quando

Marcar só depois de passar nas **duas** VMs. O que já passa no mock não conta aqui.

### F01 Dock
- [x] Mostra os apps fixados e os abertos, com marca de aberto
- [x] Clique abre, traz para frente ou minimiza
- [x] Botão direito: nova janela, fixar, tirar, fechar
- [x] Dois estilos: só ícones ou ícones com nomes
- [x] Arrastar um ícone muda a ordem, os outros abrem espaço, e a ordem continua depois de reiniciar
- [x] Clique curto continua abrindo o app; Esc cancela o arraste
- [ ] Três modos: sempre visível, some com janela maximizada, ou só com o mouse embaixo
- [x] Escondida, a janela maximizada usa a tela até embaixo; quando a dock volta, passa por cima sem redimensionar nada
- [x] Escondida, continua aberta com o ponteiro parado na borda, e nenhum clique se perde
- [ ] Encostar na borda abre rápido, passar perto não; miniatura, menu ou arraste aberto não deixam ela fugir
- [x] Muitas janelas abertas não estouram a tela
- [x] Botão direito na miniatura ou no ícone também leva a janela para outra área; soltar um arquivo na Lixeira da dock apaga

### F02 Miniaturas na dock
- [ ] Passar o mouse mostra as janelas abertas do app, sem precisar clicar
- [ ] Clicar em uma traz aquela janela; o × fecha
- [ ] App sem janela mostra só o nome
- [ ] Mais de 8 janelas vira lista
- [ ] Se o KWin não entregar a imagem, aparece a lista de nomes

### F03 Mostrar a área de trabalho
- [ ] Botão no fim da dock esconde todas as janelas
- [ ] Clicar de novo traz as mesmas janelas de volta
- [ ] Atalho Super + D

### F04 Barra de cima
- [x] Uma barra só, de ponta a ponta, solta do topo da tela (pedido seu)
- [x] Esquerda: apps e áreas numeradas. Rolar sobre os números não troca de área (pedido seu)
- [ ] Meio: relógio com data; em tela estreita, ou por escolha, ele vai para a direita
- [x] Direita: bandeja, segundo plano, teclado, rede, som
- [x] Calendário ao clicar no relógio
- [ ] Dá para escolher o que aparece

### F05 Janelas
- [x] Título no meio da janela, em seminegrito, com a mesma letra do shell (pedido seu)
- [ ] Mover, redimensionar, minimizar, maximizar, fechar
- [ ] Encaixar ao encostar na borda
- [x] Arrastar para o topo maximiza assim que a janela é empurrada contra a barra, com uma prévia de onde ela vai ficar (pedido seu)
- [x] Botões à direita ou à esquerda, em ícones ou bolinhas: Configurações → Janelas
- [x] Apps que desenham a própria barra continuam usáveis
- [x] Minimizar, maximizar e fechar iguais em todos os apps, inclusive GTK (pedido seu)
- [x] App que parou de responder não abre aviso sozinho por cima da tela, como no GNOME; só pergunta quando a pessoa manda fechar (pedido seu)

### F06 Áreas de trabalho
- [ ] De 1 a 4, trocar por clique e por atalho
- [x] Levar uma janela para outra área, pelo botão direito na dock
- [x] Escolher de 1 a 4 áreas nas Configurações
- [ ] Visão geral mostra as janelas da área. A do KWin está desligada para poupar memória; carregar só na hora de abrir

### F07 Alt + Tab
- [x] Mostra as janelas na ordem de uso
- [x] Mouse parado não rouba a seleção; clicar em uma miniatura escolhe
- [x] Miniaturas ao vivo, com o nosso visual e a cor de destaque
- [x] Esc cancela

### F08 Tela de apps
- [x] Ficam fora as peças do foot (Client e Server) e, no Arch, as ferramentas do Qt e de vídeo que o KWin traz junto (pedido seu). Se você instalar uma delas por conta própria, ela aparece
- [x] Lista os apps instalados, com busca
- [ ] Categorias
- [ ] Fixar na dock por aqui
- [ ] Cabe em janela estreita

### F09 Busca rápida
- [x] Super + Espaço ou a lupa da barra abre no centro
- [x] Acha apps, janelas, arquivos, configurações e ações; faz conta e copia o resultado
- [x] Não precisa de acento
- [x] Setas e Enter bastam; Esc fecha
- [x] A lista de arquivos só ocupa memória enquanto a busca está aberta

### F10 Arquivos na área de trabalho
- [x] É a pasta Desktop de verdade: o que aparece aqui aparece no app Arquivos
- [x] Botão direito cria pasta ou arquivo onde você clicou, já no modo de renomear
- [x] Abrir, renomear, recortar, copiar, colar
- [x] Nome repetido é recusado, sem apagar nada
- [x] Apagar vai para a lixeira do sistema e dá para restaurar
- [x] Mudança feita por outro app aparece sozinha
- [x] Copiar e mover guardam a data e as permissões. O que demora mostra o andamento, com um × para parar, e nada fica pela metade com o nome certo
- [x] Mover para outro disco só apaga o original depois de tudo gravado lá
- [x] Atalho (.desktop) que não é do sistema mostra o comando e pergunta antes de rodar; se o arquivo mudar, pergunta de novo
- [x] Esvaziar a lixeira pergunta antes e esvazia de verdade, mesmo o que o GNOME esquece por ter nome repetido

### F11 Ícones em grade
- [x] Arrastar um ícone mostra a célula onde ele vai cair
- [x] O lugar continua depois de reiniciar
- [x] Célula ocupada: vai para a livre mais perto, nunca um em cima do outro
- [x] Arrastar no vazio seleciona vários; Ctrl + clique soma ou tira
- [x] O grupo anda junto e mantém o desenho
- [x] Soltar em pasta ou lixeira guarda ou apaga; Esc cancela
- [x] Arrastar entre a área de trabalho e o app Arquivos, nos dois sentidos. Para cá: mesmo disco move, outro disco copia. Para lá, quem decide é o app Arquivos, e hoje ele copia
- [x] Organizar por nome ou por tipo
- [x] Trocar a resolução não perde o lugar guardado

### F12 Painel rápido
- [x] Wi-Fi com senha, som, não perturbe, luz noturna, tema, teclado
- [x] Som e microfone na primeira tela, um embaixo do outro; o ícone silencia e a seta escolhe o aparelho (pedido seu)
- [ ] Bluetooth: pronto, mas a VM não tem adaptador para testar
- [ ] Volume por app, escolha da saída e música: prontos, falta testar com um app tocando
- [x] Teclas de volume do teclado, com indicador na tela

### F13 Avisos
- [x] Aparece no canto, some sozinho, fica na lista; os botões do aviso respondem ao app
- [x] Não perturbe
- [x] Título de janela, aviso, rede e arquivo são só texto: nenhum faz o shell buscar algo na internet
- [ ] Escolha por app

### F14 Apps em segundo plano
- [x] Lista o que roda sem janela, mesmo sem ícone na bandeja
- [x] Mostra memória e permite encerrar

### F15 Captura de tela
- [x] Tela, janela ou pedaço, com Print
- [x] Shift + Print pega a tela inteira na hora; Alt + Print, a janela em uso
- [x] Copia e salva em Imagens/Capturas de tela; o aviso abre a imagem ou a pasta
- [ ] Gravar vídeo da tela

### F16 Bloqueio e desligar
- [x] Bloqueio seguro, feito pelo KWin e não por uma janela nossa
- [x] Nada digitado no bloqueio chega aos apps
- [x] A pergunta de desligar cabe em telas estreitas (a partir de 640 de largura)
- [x] Desligar pelo botão, testado no Fedora e no Arch
- [x] Sair, reiniciar e desligar esperam se um app avisou que tem algo por salvar, ou se há cópia no meio; dá para seguir mesmo assim. App que não avisa o sistema não entra nessa conta
- [ ] Suspender e reiniciar: a tela pergunta antes; falta testar cada ação. Sair já passou
- [x] Janela nossa que pede a senha de administrador quando um app quer mexer no sistema

### F17 Configurações
- [x] Janela própria, aberta pela engrenagem do painel rápido e da tela de apps, e listada como app
- [x] Primeiras páginas: Rede, Bluetooth, Tela (luz noturna), Som, Aparência, Dock, Avisos, Teclado e Sistema
- [x] Tela: resolução, Hz e tamanho de tudo; se a imagem sumir, volta sozinha em 15 segundos
- [x] Papel de parede, também na tela de bloqueio
- [x] Área de trabalho: ícones e quantas áreas
- [x] Atalhos: trocar qualquer um, com aviso se a tecla já tem dono, e atalho para abrir um app
- [x] Teclado: adicionar com busca (nomes no idioma do shell, acha "ABNT2"), tirar, arrastar para mudar a ordem, até quatro, e uma caixa para testar os acentos
- [x] "Voltar ao padrão" em cada página
- [x] Busca
- [ ] Todas as linhas de ordem 1 em [settings.md](settings.md)
- [ ] Salvar, carregar e restaurar tudo

### F18 Boas-vindas
- [x] Dentro de uma janela normal, fundo sólido
- [x] Abertura animada (pedido seu): "Olá" grande em seis idiomas, letra por letra, com manchas de cor passeando devagar pelo fundo todo. Sem ícone nem mascote. Com as animações em Nenhuma, fica parada
- [x] Um assunto por passo, e o idioma sempre primeiro: idioma, teclado, internet, visual, dock e janelas, apps que faltam, atalhos. Cada parte entra subindo, uma depois da outra
- [x] O passo da internet só aparece quando há o que escolher; com cabo ligado e sem Wi-Fi, some
- [x] Aparece uma vez e dá para abrir de novo em Configurações → Sistema ou pela busca, tanto a rápida quanto a das Configurações, que abrem a janela direto; pular ou fechar também conta como visto
- [x] Apps que faltam (pedido seu): navegador, arquivos, terminal, bloco de notas, fotos e vídeos. Só mostra o que o computador não tem, com nada marcado; se não falta nada, o passo nem aparece
- [x] Instala pelo dnf ou pelo pacman, com a senha do sistema; dá para continuar usando, e fechar a janela ou o shell reiniciar não interrompe
- [x] Se não der certo, diz o motivo: sem internet, senha cancelada, sem espaço, sistema desatualizado ou outro programa instalando

### F19 Animações
- [x] Efeito próprio no KWin (`duck-shell/system/effect`): abrir, fechar, minimizar até o ícone da dock, maximizar e encaixar, com os tempos da tabela em [architecture.md](architecture.md)
- [x] Os efeitos do KDE que fariam o mesmo ficam desligados; os painéis do shell não ganham animação dobrada
- [x] Minimizar e voltar podem ser interrompidos no meio, sem pulo
- [x] De uma metade da tela para a outra, a janela desliza em vez de saltar
- [x] Ícone da dock pulsa enquanto o app abre
- [x] Velocidade: Nenhuma, Rápidas, Normais e Lentas, para janelas e shell juntos
- [ ] Sem quadro perdido no monitor do PC

### F20 Pendrive e discos
- [x] Conectou, fica pronto sozinho em cerca de 2 segundos, com um aviso: "Abrir" e "Ejetar"
- [x] Aparece na área de trabalho, com "Ejetar" no botão direito (pedido seu); arrastar um arquivo para ele copia
- [x] Ejetar também pela busca rápida e em Configurações → Discos e pendrives
- [x] Ejetar espera terminar de gravar, avisa "Não tire ainda" e só no fim diz que pode tirar
- [x] Se algo ainda usa o pendrive, não solta e diz qual app fechar
- [x] Tirado sem ejetar: avisa para conferir o que foi copiado
- [x] Com senha (LUKS): pede a senha e tranca de novo ao ejetar
- [x] Com a tela bloqueada, nada que se conecte é aberto
- [x] FAT e exFAT, os formatos mais comuns
- [ ] Pendrive sem formatar: hoje não acontece nada; dizer o que houve
- [x] Mostrar o andamento de uma cópia grande
- [ ] Testar NTFS, CD, cartão de memória e um pendrive de verdade

### F21 Histórico do que foi copiado
- [ ] Atalho abre a lista; clicar cola
- [ ] Senha copiada não fica guardada

### F22 Compartilhar tela
- [x] Escolher a tela e receber a imagem, pelo mesmo caminho que o navegador usa
- [ ] Testar numa chamada de vídeo de verdade, com tela e com janela
- [x] Janela nossa para escolher: tela inteira ou uma janela só
- [x] Botão "Parar" na barra enquanto alguém recebe a imagem

### F23 Tela de login
- [ ] GDM no começo; a nossa só depois de tudo estável

### F24 Desinstalar apps
- [ ] Em Configurações → Apps instalados, no botão direito da dock e da tela de apps
- [ ] Mostra antes o espaço liberado, as janelas que vão fechar e o que mais seria removido junto
- [ ] Apagar os dados do app é escolha à parte, desligada por padrão
- [ ] Pede a senha pelo sistema; quem remove é o Flatpak, o dnf (Fedora) ou o pacman (Arch)
- [ ] Peça do sistema e do próprio shell não pode ser removida
- [ ] Trabalho não salvo não se perde; se falhar, o app continua lá e o erro aparece

### F25 Terminal
- [x] Super + Enter abre o terminal que a pessoa já usa
- [x] Escolher qual em Configurações → Apps padrão; sem escolha, vale o que está na dock
- [x] "Abrir no terminal" no botão direito da área de trabalho e das pastas, já naquela pasta
- [x] Programas de texto, como o htop, abrem dentro dele
- [x] No primeiro uso a dock copia os favoritos do GNOME
- [x] Sem nenhum terminal, pergunta antes de instalar

### F26 Energia
- [x] Sem ninguém mexer, a tela escurece por 5 segundos e apaga; mexer cancela ou acende. De fábrica, 5 minutos
- [x] Pede a senha na volta, quando a tela apaga e quando o computador suspende; dá para desligar
- [x] Suspender sozinho; de fábrica, nunca, porque downloads e máquinas virtuais param
- [x] Vídeo, chamada ou download seguram a tela ou a suspensão, e a página Energia mostra quem está segurando
- [x] Botão de ligar do computador: perguntar (de fábrica), suspender, desligar ou nada
- [ ] Testar com um navegador e um vídeo de verdade
- [ ] Testar suspender e voltar no PC. Nas VMs suspende e acorda, mas a placa de vídeo virtual não volta e a tela trava

### F27 Quedas e registro
- [x] O shell cai: volta sozinho em cerca de 2 segundos, com os apps abertos
- [x] O shell congela: é religado em cerca de 30 segundos
- [x] Enquanto o shell está fora do ar, o KWin bloqueia a tela parada no lugar dele
- [x] Uma versão nova não abre: volta sozinho para a última que funcionou. Sem nenhuma guardada, abre um terminal com ajuda
- [x] Arquivo de escolhas estragado: volta a última cópia boa; valor sem sentido volta ao de fábrica sem mexer nos outros
- [x] O KWin cai: a sessão volta em 2 a 3 segundos e, se a tela estava bloqueada, continua bloqueada
- [x] Um aviso conta o que houve, com "Ver detalhes"
- [x] Configurações → Problemas: quedas dos últimos 30 dias por programa, com "Ver" e "Copiar"; diz quando o programa nem está mais instalado. Nada sai do computador
- [ ] Quando o KWin cai, os apps abertos fecham e o que não foi salvo se perde. Ver se dá para salvar pelo menos alguns
- [ ] KWin congelado, sem cair: hoje nada percebe

### F28 Idioma
- [x] Lista com busca de 47 idiomas, cada um escrito nele mesmo; nas boas-vindas e em Configurações → Idioma
- [x] O shell fala português, inglês e espanhol, e troca na hora: barra, menus, avisos, datas, bloqueio, Alt + Tab, nomes dos teclados e a busca
- [x] Em um idioma que o shell ainda não fala, ele aparece em inglês e os outros apps usam o escolhido
- [x] Os outros apps mudam na próxima entrada. Se o sistema não tem o idioma, um botão instala, com a senha do sistema
- [x] Sem escolha, vale o idioma do sistema
- [ ] O Firefox do Arch precisa de um pacote de idioma, que o botão tenta instalar junto; com o sistema desatualizado ele fica em inglês até atualizar
- [ ] Mais traduções: cada uma é um arquivo em `duck-shell/lang`
- [ ] Datas e números em um formato diferente do idioma
- [ ] O terminal de socorro, que só aparece quando o shell não abre de jeito nenhum, ainda é só em português
