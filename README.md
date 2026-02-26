# Hello GTK Vala

A GTK4/Adwaita hello world template using Vala, Blueprint, and Meson.

## Dependencies

- [Vala](https://vala.dev/) (>= 0.56)
- [GTK 4](https://gtk.org/) (>= 4.12)
- [libadwaita](https://gnome.pages.gitlab.gnome.org/libadwaita/) (>= 1.4)
- [Blueprint Compiler](https://jwestman.pages.gitlab.gnome.org/blueprint-compiler/) (>= 0.14)
- [Meson](https://mesonbuild.com/) (>= 0.62)

You can verify everything is installed by running:
```sh
./check-deps.sh
```

### Ubuntu / Debian

```sh
sudo apt install meson valac libgtk-4-dev libadwaita-1-dev blueprint-compiler
```

### Fedora

```sh
sudo dnf install meson vala gtk4-devel libadwaita-devel blueprint-compiler
```

### Arch Linux

```sh
sudo pacman -S meson vala gtk4 libadwaita blueprint-compiler
```

## Build & Run

```sh
meson setup build
meson compile -C build && ninja -C build run
```

To reconfigure after changing `meson.build`:
```sh
meson setup build --reconfigure
```

## Flatpak

Install the GNOME SDK and Vala extension:
```sh
flatpak install flathub org.gnome.Sdk//48 org.gnome.Platform//48
flatpak install flathub org.freedesktop.Sdk.Extension.vala//24.08
```

Build and install:
```sh
flatpak-builder --user --install --force-clean build-flatpak com.example.HelloGtkVala.json
```

Run:
```sh
flatpak run com.example.HelloGtkVala
```

## Rename / Customize

A script is included to rename the entire project — app ID, display name, namespace, and developer name — across all files:

```sh
./rename-project.sh <app-id> <human-name> [developer-name]
```

Example:
```sh
./rename-project.sh com.github.alice.CoolApp "Cool App" "Alice"
```

This will:
- Rename all files containing the app ID (manifest, desktop file, icon, etc.)
- Replace the app ID, namespace, project slug, and developer name in every source file
- Update the GResource path, Blueprint template name, and Flatpak manifest

## Translations (i18n)

Translatable strings are marked with `_()` in Vala and Blueprint files. The i18n workflow uses gettext via Meson.

### Setup

1. Any file with translatable strings must be listed in `po/POTFILES`
2. Supported language codes go in `po/LINGUAS` (one per line, e.g. `fr`, `de`, `es`)

### Workflow

Generate or update the `.pot` template (run after adding/changing translatable strings):
```sh
meson compile -C build hello-gtk-vala-pot
```

Add a new language (e.g. French):
```sh
echo "fr" >> po/LINGUAS
cd build && msginit -i po/hello-gtk-vala.pot -o ../po/fr.po -l fr
```

Update all existing `.po` files after the `.pot` changes:
```sh
meson compile -C build hello-gtk-vala-update-po
```

The `.mo` binary files are compiled automatically during the normal build.

## Project Structure

```
hello-gtk-vala/
├── meson.build                                # Root build config
├── com.example.HelloGtkVala.json              # Flatpak manifest
├── rename-project.sh                          # Project renaming script
├── check-deps.sh                              # Dependency checker
├── src/
│   ├── meson.build                            # Source build config
│   ├── main.vala                              # Entry point
│   ├── application.vala                       # Adw.Application subclass
│   ├── window.vala                            # Window (GtkTemplate)
│   ├── window.blp                             # Blueprint UI definition
│   └── hello-gtk-vala.gresource.xml           # GResource manifest
├── data/
│   ├── meson.build                            # Data install rules
│   ├── com.example.HelloGtkVala.desktop.in    # Desktop entry
│   ├── com.example.HelloGtkVala.metainfo.xml.in # AppStream metainfo
│   ├── com.example.HelloGtkVala.gschema.xml   # GSettings schema
│   └── icons/hicolor/scalable/apps/
│       └── com.example.HelloGtkVala.svg       # App icon
└── po/
    ├── meson.build                            # i18n config
    ├── POTFILES                               # Translatable files
    └── LINGUAS                                # Languages list
```

## Documentation

- [Vala Documentation](https://docs.vala.dev/)
- [Vala Tutorial](https://docs.vala.dev/tutorials/programming-language/main.html)
- [GTK 4 API Reference](https://docs.gtk.org/gtk4/)
- [libadwaita API Reference](https://gnome.pages.gitlab.gnome.org/libadwaita/doc/1-latest/)
- [Blueprint Compiler Documentation](https://gnome.pages.gitlab.gnome.org/blueprint-compiler/)
- [Meson Build System](https://mesonbuild.com/Manual.html)
- [Flatpak Builder Documentation](https://docs.flatpak.org/en/latest/flatpak-builder.html)
- [GNOME Human Interface Guidelines](https://developer.gnome.org/hig/)

## License

GPL-3.0-or-later
