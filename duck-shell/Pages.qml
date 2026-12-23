pragma Singleton
import QtQuick
import Quickshell

// As páginas das Configurações e o que há em cada uma, para o menu lateral e para as buscas.
Singleton {
    readonly property var groups: [
        [qsTr("Conexões"), [["net", qsTr("Rede"), "wifi"], ["bt", "Bluetooth", "bt"]]],
        [qsTr("Tela e som"), [["screen", qsTr("Tela"), "screen"], ["sound", qsTr("Som"), "vol"]]],
        [qsTr("Visual"), [["look", qsTr("Aparência"), "brush"], ["dock", "Dock", "dock"], ["desk", qsTr("Área de trabalho"), "desk"], ["win", qsTr("Janelas"), "window"]]],
        [qsTr("Uso"), [["lang", qsTr("Idioma"), "globe"], ["notices", qsTr("Avisos"), "bell"], ["keyboard", qsTr("Teclado"), "keyb"], ["keys", qsTr("Atalhos"), "spark"], ["apps", qsTr("Apps padrão"), "grid"]]],
        [qsTr("Computador"), [["disks", qsTr("Discos e pendrives"), "disk"], ["power", qsTr("Energia"), "power"], ["problems", qsTr("Problemas"), "report"], ["system", qsTr("Sistema"), "info"]]]]
    readonly property var list: [].concat(...groups.map(g => g[1]))
    function find(id) { return list.find(p => p[0] === id) ?? list.find(p => p[0] === "look"); }
    // [nome, página, outras palavras, o que abrir no lugar da página]
    function open(id, instead) { if (instead === "welcome") Ui.openWelcome(); else Ui.openSettings(id); }
    readonly property var items: [
        [qsTr("Rede sem fio"), "net", qsTr("wifi internet senha")], [qsTr("Rede com cabo"), "net", qsTr("ethernet internet")], [qsTr("Parear aparelho"), "bt", qsTr("fone mouse teclado controle")],
        [qsTr("Resolução"), "screen", qsTr("monitor tamanho 1080 1440 4k")], [qsTr("Atualização da tela"), "screen", qsTr("hz hertz taxa")], [qsTr("Tamanho de tudo"), "screen", qsTr("escala zoom letra")], [qsTr("Luz noturna"), "screen", qsTr("cor quente noite")],
        [qsTr("Volume"), "sound", qsTr("audio som")], [qsTr("Saída de som"), "sound", qsTr("caixa fone hdmi")], [qsTr("Microfone"), "sound", qsTr("entrada gravar")],
        [qsTr("Tema claro ou escuro"), "look", qsTr("modo noite dark light")], [qsTr("Papel de parede"), "look", qsTr("fundo imagem foto wallpaper")], [qsTr("Cor de destaque"), "look", qsTr("carmim azul verde")], [qsTr("Animações"), "look", qsTr("efeitos movimento velocidade rapido lento reduzir desligar")], [qsTr("Botões das janelas em ícones ou bolinhas"), "win", qsTr("mac estilo fechar minimizar maximizar")], [qsTr("Lado dos botões das janelas"), "win", qsTr("mac esquerda direita fechar minimizar maximizar")], [qsTr("Opacidade"), "look", qsTr("vidro transparencia transparente")],
        [qsTr("Tamanho dos ícones da dock"), "dock", qsTr("barra")], [qsTr("Esconder a dock"), "dock", qsTr("ocultar automatica")], [qsTr("Dock com nomes"), "dock", qsTr("estilo titulos barra de tarefas")],
        [qsTr("Ícones na área de trabalho"), "desk", qsTr("arquivos pastas mostrar esconder")], [qsTr("Organizar os ícones"), "desk", qsTr("nome tipo grade")],
        [qsTr("Não perturbe"), "notices", qsTr("silencio notificacoes")], [qsTr("Trocar o idioma"), "lang", qsTr("lingua portugues ingles espanhol traducao language english")], [qsTr("Adicionar teclado"), "keyboard", qsTr("layout idioma portugues ingles abnt abnt2 internacional")], [qsTr("Trocar o teclado"), "keyboard", qsTr("layout idioma ordem tirar")], [qsTr("Terminal padrão"), "apps", qsTr("console linha de comando")], [qsTr("Boas-vindas"), "system", qsTr("primeiros passos comecar tour instalar apps"), "welcome"], [qsTr("Trocar atalhos"), "keys", qsTr("teclas print super")], [qsTr("Apagar a tela"), "power", qsTr("desligar monitor descanso tempo ocioso")], [qsTr("Suspender sozinho"), "power", qsTr("dormir energia hibernar")], [qsTr("Pedir a senha ao voltar"), "power", qsTr("bloquear bloqueio travar")], [qsTr("Botão de ligar"), "power", qsTr("desligar")], [qsTr("Ejetar pendrive"), "disks", qsTr("usb hd ssd externo tirar remover seguranca armazenamento cartao")], [qsTr("Pendrive na área de trabalho"), "disks", qsTr("usb disco icone mostrar")], [qsTr("Programas que caíram"), "problems", qsTr("crash erro travou fechou sozinho falha")], [qsTr("Registro do shell"), "problems", qsTr("log logs erro diagnostico")], [qsTr("Versão do sistema"), "system", qsTr("memoria processador disco kernel sobre")]]
}
