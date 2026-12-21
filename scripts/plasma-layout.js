// Layout do Plasma parecido com o nosso shell: barra no topo + dock flutuante.
panels().forEach(p => p.remove());
const top_ = new Panel;
top_.location = "top"; top_.height = 32; top_.floating = false;
["org.kde.plasma.pager", "org.kde.plasma.kickoff", "org.kde.plasma.panelspacer", "org.kde.plasma.digitalclock",
 "org.kde.plasma.panelspacer", "org.kde.plasma.systemtray"].forEach(w => top_.addWidget(w));
const dock = new Panel;
dock.location = "bottom"; dock.height = 64; dock.floating = true; dock.alignment = "center"; dock.lengthMode = "fit";
const tasks = dock.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", ["org.gnome.Nautilus", "foot", "org.gnome.TextEditor", "org.gnome.Calculator"].map(a => `applications:${a}.desktop`));
