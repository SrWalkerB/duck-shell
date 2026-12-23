# Andamento

O que estamos fazendo agora. Atualizar no fim de cada etapa.

**Agora:** etapa 1, no Duck Shell de verdade (`duck-shell/`).
**Peças do KDE que faltam trocar:** só a que desenha as miniaturas (`kpipewire`).
**Próxima:** várias telas, instalar e remover com um comando.

## Etapas

Cada etapa termina com testes nas duas VMs e a sua aprovação.

### 0. Preparar
- [x] Mock navegável
- [x] Features numeradas e documentação
- [x] Escolher a base: KWin + Quickshell
- [x] Escolher o nome
- [x] VM com Fedora 45, ao lado da VM com Arch

### 1. Tirar os riscos
- [x] A dock mostra as janelas reais do KWin (F01)
- [x] Miniatura ao vivo na dock (F02)
- [x] Miniatura no Alt + Tab (F07)
- [x] Tela de bloqueio com o nosso visual (F16)
- [x] Compartilhar tela (F22)
- [x] Captura de tela com o nosso visual (F15)
- [ ] Medir Hyprland, GNOME e o nosso nas mesmas condições

### 2. Visual da dock e da barra
- [x] Dock e barra com cores, tamanhos e vidro do mock
- [x] Dock: arrastar para ordenar, menu do botão direito, estilo com nomes
- [x] Barra: apps, rede, som, microfone, teclado, segundo plano, calendário e avisos
- [x] Barra de título das janelas com o nosso visual (F05)
- [ ] Vidro com desfoque no Fedora: o Quickshell 0.2 de lá não tem, o 0.3 do Arch tem
- [x] Animações das janelas (F19); falta conferir no monitor do PC

### 3. Uso diário
- [x] F07, F09, F10 e F11
- [x] Apagar a tela, suspender e botão de ligar (F26)
- [ ] O que falta em F06, F08, F12, F13 e F14
- [ ] F03, F18 e F21 logo depois

### 4. Configurações
- [ ] F17, primeiro as linhas de ordem 1 em [settings.md](settings.md)
- [ ] F20 e F24

### 5. Pronto para o PC
- [ ] Um comando instala e outro remove tudo, sem mexer no GNOME. Atenção: ícones, fonte, tema e botões dos apps GTK são ajustes da conta e valem também dentro do GNOME; guardar os antigos ao entrar e devolver ao sair
- [ ] Todas as features de ordem 1 prontas nas duas VMs
- [ ] Metas de [project.md](project.md) batidas na VM com Fedora

### 6. No PC
- [ ] Entra como opção extra na tela de login
- [ ] Medir de novo, com a placa de vídeo real
- [ ] Uma semana de uso, anotando o que incomoda

## Esperando você

- Testar no mock as features marcadas como "ver" em [features.md](features.md)

## Histórico

- **2026-12-21**: testamos labwc, Hyprland, KWin, DMS e Plasma em VM. Escolhida a variação D do desenho. Mock pronto com dock, busca, configurações, boas-vindas e ícones em grade. KWin escolhido como base. Alvo definido: velocidade de Hyprland + Arch, no Fedora.
- **2026-12-21**: nasce o Duck Shell de verdade. Papel de parede, barra e dock rodando em KWin no Arch e no Fedora, com 12 testes de mouse passando nos dois.
- **2026-12-21**: barra completa, tela de bloqueio, compartilhamento de tela e moldura das janelas funcionando no Arch e no Fedora. 45 testes automáticos em cada um, mais 5 de Wi-Fi só no Arch.
- **2026-12-21**: tirado o KDE Plasma da instalação no Fedora. Vieram junto dele, sem necessidade, 70 pacotes e as configurações do KDE.
- **2026-12-21**: decidido: só entra o KWin e o que ele exige. Nascem o nosso módulo de janelas, o pedido de senha de administrador e o compartilhamento de tela, no lugar das peças do Plasma. Na VM Fedora de teste saíram 53 pacotes.
- **2026-12-21**: primeira versão da janela de Configurações, com a engrenagem nos dois painéis. A VM Fedora ficou só com o shell, sem apps.
- **2026-12-21**: print de tela, busca rápida, arquivos na área de trabalho, resto da dock, Alt + Tab com miniaturas e mais quatro partes das Configurações (resolução, papel de parede, área de trabalho e atalhos). A VM Arch também ficou sem o Plasma: 131 pacotes a menos.
- **2026-12-21**: terminal integrado (F25). O projeto ganha README com fotos, `build.sh` e `start.sh`.
- **2026-12-22**: o shell aguenta quedas (F27): volta sozinho, volta para a versão anterior se a nova não abrir, protege o arquivo de escolhas e ganha a página Problemas. A janela da VM não congela mais ao mudar de tamanho.
- **2026-12-22**: pendrives (F20): prontos ao conectar, na área de trabalho, ejetar que espera terminar de gravar, e senha.
- **2026-12-22**: barra de cima inteira e solta do topo, no lugar das três pílulas; título das janelas no meio e em seminegrito; VM `arch` com 2 GB.
- **2026-12-22**: tela de boas-vindas (F18), que também oferece os apps básicos que faltam no computador.
- **2026-12-22**: idioma (F28): o shell fala português, inglês e espanhol e troca na hora. Boas-vindas refeita: abertura animada, um assunto por passo, idioma primeiro, teclados de arrastar.
- **2026-12-22**: revisão geral e cinco correções: atalho desconhecido pergunta antes de rodar, HTML em títulos e avisos não busca nada na internet, desligar espera quem tem algo por salvar, a tela bloqueia mesmo sem o shell, e copiar guarda as datas e mostra o andamento.
- **2026-12-23**: buscar "Boas-vindas" abre a janela, em vez de só a página Sistema; rolar uma página das Configurações com o mouse sobre uma barra deslizante não muda mais o valor.
- **2026-12-23**: fluidez medida pela primeira vez: 1 a 2% de quadros perdidos em VM com o PC livre. Segunda revisão geral, com cerca de 30 correções; as principais: a barra mostra a área certa depois de entrar, a senha digitada logo que a tela bloqueia não se perde, e uma janela que vai de uma metade da tela para a outra desliza.
