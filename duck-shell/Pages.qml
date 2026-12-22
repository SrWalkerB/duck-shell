pragma Singleton
import QtQuick
import Quickshell

// As páginas das Configurações e o que há em cada uma, para o menu lateral e para as buscas.
Singleton {
    readonly property var groups: [
        ["Conexões", [["net", "Rede", "wifi"], ["bt", "Bluetooth", "bt"]]],
        ["Tela e som", [["screen", "Tela", "screen"], ["sound", "Som", "vol"]]],
        ["Visual", [["look", "Aparência", "brush"], ["dock", "Dock", "dock"], ["desk", "Área de trabalho", "desk"], ["win", "Janelas", "window"]]],
        ["Uso", [["notices", "Avisos", "bell"], ["keyboard", "Teclado", "keyb"], ["keys", "Atalhos", "spark"], ["apps", "Apps padrão", "grid"]]],
        ["Computador", [["disks", "Discos e pendrives", "disk"], ["power", "Energia", "power"], ["problems", "Problemas", "report"], ["system", "Sistema", "info"]]]]
    readonly property var list: [].concat(...groups.map(g => g[1]))
    function find(id) { return list.find(p => p[0] === id) ?? list.find(p => p[0] === "look"); }
    // [nome, página, outras palavras]
    readonly property var items: [
        ["Rede sem fio", "net", "wifi internet senha"], ["Rede com cabo", "net", "ethernet internet"], ["Parear aparelho", "bt", "fone mouse teclado controle"],
        ["Resolução", "screen", "monitor tamanho 1080 1440 4k"], ["Atualização da tela", "screen", "hz hertz taxa"], ["Tamanho de tudo", "screen", "escala zoom letra"], ["Luz noturna", "screen", "cor quente noite"],
        ["Volume", "sound", "audio som"], ["Saída de som", "sound", "caixa fone hdmi"], ["Microfone", "sound", "entrada gravar"],
        ["Tema claro ou escuro", "look", "modo noite dark light"], ["Papel de parede", "look", "fundo imagem foto wallpaper"], ["Cor de destaque", "look", "carmim azul verde"], ["Animações", "look", "efeitos movimento velocidade rapido lento reduzir desligar"], ["Botões das janelas em ícones ou bolinhas", "win", "mac estilo fechar minimizar maximizar"], ["Lado dos botões das janelas", "win", "mac esquerda direita fechar minimizar maximizar"], ["Opacidade", "look", "vidro transparencia transparente"],
        ["Tamanho dos ícones da dock", "dock", "barra"], ["Esconder a dock", "dock", "ocultar automatica"], ["Dock com nomes", "dock", "estilo titulos barra de tarefas"],
        ["Ícones na área de trabalho", "desk", "arquivos pastas mostrar esconder"], ["Organizar os ícones", "desk", "nome tipo grade"],
        ["Não perturbe", "notices", "silencio notificacoes"], ["Adicionar teclado", "keyboard", "layout idioma portugues ingles abnt abnt2 internacional"], ["Trocar o teclado", "keyboard", "layout idioma ordem tirar"], ["Terminal padrão", "apps", "console linha de comando"], ["Boas-vindas", "system", "primeiros passos comecar tour instalar apps"], ["Trocar atalhos", "keys", "teclas print super"], ["Apagar a tela", "power", "desligar monitor descanso tempo ocioso"], ["Suspender sozinho", "power", "dormir energia hibernar"], ["Pedir a senha ao voltar", "power", "bloquear bloqueio travar"], ["Botão de ligar", "power", "desligar"], ["Ejetar pendrive", "disks", "usb hd ssd externo tirar remover seguranca armazenamento cartao"], ["Pendrive na área de trabalho", "disks", "usb disco icone mostrar"], ["Programas que caíram", "problems", "crash erro travou fechou sozinho falha"], ["Registro do shell", "problems", "log logs erro diagnostico"], ["Versão do sistema", "system", "memoria processador disco kernel sobre"]]
}
