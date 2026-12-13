// FluxDev desktop layout: animated GIF wallpaper + floating pill panel.
// UNTESTED — verify in a VM; Plasma layout JS APIs shift between versions.

var desktopsArray = desktops();
for (var i = 0; i < desktopsArray.length; i++) {
    var d = desktopsArray[i];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    d.writeConfig("Image", "file:///usr/share/wallpapers/fluxdev/fluxdev-wallpaper-animated.webp");
    d.writeConfig("FillMode", "2");
}

var panel = new Panel;
panel.location = "bottom";
panel.floating = true;
panel.height = 48;
panel.alignment = "center";
panel.lengthMode = "fit";
panel.addWidget("org.kde.plasma.kickoff");
panel.addWidget("org.kde.plasma.icontasks");
panel.addWidget("org.kde.plasma.systemtray");
panel.addWidget("com.fluxdev.clock");
