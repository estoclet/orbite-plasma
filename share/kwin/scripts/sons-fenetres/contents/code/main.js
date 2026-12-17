// Joue « window-minimized » quand une fenêtre normale est réduite.
function jouer(nom) {
    callDBus("org.freedesktop.systemd1", "/org/freedesktop/systemd1",
             "org.freedesktop.systemd1.Manager", "StartUnit",
             "son-evenement@" + nom + ".service", "replace");
}

function suivre(fenetre) {
    if (!fenetre.normalWindow) return;
    fenetre.minimizedChanged.connect(function () {
        if (fenetre.minimized) jouer("window-minimized");
    });
}

workspace.windowList().forEach(suivre);
workspace.windowAdded.connect(suivre);
