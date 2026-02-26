---
name: developing-gtk-apps-vala
description: Use when building GTK 4/libadwaita applications in Vala; before writing app boilerplate; when debugging threading, signals, or lifecycle issues; when setting up GSettings, resources, or packaging; delegates UI/widget decisions to designing-gnome-ui-vala skill
---

# Developing GTK Apps (Vala)

Build robust GTK 4/libadwaita applications in Vala with correct architecture, lifecycle, and patterns.

**Core principle:** Get the foundation right before the UI. Application lifecycle, threading model, and resource management are where most GTK apps break.

**Relationship to UI skill:** This skill handles architecture and plumbing. For widget selection, layout, and HIG compliance, use `designing-gnome-ui-vala`.

## Decision Flow

| Task | Use |
|------|-----|
| Which widget for settings? | designing-gnome-ui-vala |
| How to structure preferences window? | designing-gnome-ui-vala |
| App crashes on startup | THIS SKILL |
| UI freezes during operation | THIS SKILL |
| How to save user preferences | THIS SKILL (GSettings) |
| Signal not firing/memory leak | THIS SKILL |
| Setting up new app boilerplate | THIS SKILL |
| Packaging for Flatpak | THIS SKILL |

## What's Current (libadwaita 1.7+, GTK 4.18+)

**API deprecations to avoid:**
- `Gtk.ShortcutsWindow` → Use `Adw.ShortcutsDialog` (libadwaita 1.8+)
- `.dim-label` CSS class → Use `.dimmed` class
- X11/Broadway backends are deprecated in GTK 4 (removal planned for GTK 5)

**New patterns (libadwaita 1.6-1.8):**
- `Adw.Spinner` - Preferred over `Gtk.Spinner`
- `Adw.ToggleGroup` - Replaces multiple exclusive `Gtk.ToggleButton` instances
- `Adw.BottomSheet` - Persistent bottom sheets
- `Adw.WrapBox` - Box that wraps children to new lines
- `Adw.InlineViewSwitcher` - For cards, sidebars, boxed lists

## Application Boilerplate

```vala
public class MyApp : Adw.Application {
    public MyApp () {
        Object (
            application_id: "com.example.MyApp",
            flags: ApplicationFlags.DEFAULT_FLAGS
        );
    }

    protected override void activate () {
        var win = this.active_window;
        if (win == null) {
            win = new MyWindow (this);
        }
        win.present ();
    }
}

public class MyWindow : Adw.ApplicationWindow {
    public MyWindow (Gtk.Application app) {
        Object (application: app);
        this.set_default_size (800, 600);
    }
}

int main (string[] args) {
    var app = new MyApp ();
    return app.run (args);
}
```

### Application ID Rules

| Rule | Example |
|------|---------|
| Reverse domain notation | `com.example.AppName` |
| Only alphanumeric + dots | `org.gnome.TextEditor` |
| Min 2 segments | `com.myapp` (not `myapp`) |
| Match desktop file | `com.example.MyApp.desktop` |

### Lifecycle Signals

| Signal | When | Use For |
|--------|------|---------|
| `startup` | Once, app launches | Actions, CSS, GSettings |
| `activate` | Each launch/raise | Create/present window |
| `shutdown` | App exits | Save state, cleanup |
| `open` | Files passed to app | Handle file arguments |

```vala
protected override void startup () {
    base.startup ();  // Chain up FIRST
    this.setup_actions ();
}
```

## Threading - The Critical Rule

**GTK is single-threaded. All UI calls MUST happen on the main thread.**

```vala
// WRONG - will crash
void background_task () {
    string result = slow_computation ();
    this.label.label = result;  // CRASH
}

// RIGHT - use Idle.add
void background_task () {
    string result = slow_computation ();
    Idle.add (() => {
        this.label.label = result;
        return Source.REMOVE;
    });
}

new Thread<void> ("worker", () => background_task ());
```

### Async Pattern (Preferred in Vala)

Vala has first-class async support which is cleaner than manual threading:

```vala
// Async method - runs on main loop, yields during I/O
private async void load_data () {
    try {
        // This yields to the main loop, no thread needed
        var file = File.new_for_path ("data.json");
        var stream = yield file.read_async (Priority.DEFAULT);
        var data = yield read_stream_async (stream);

        // Back on main thread automatically - safe to touch UI
        this.label.label = data;
    } catch (Error e) {
        warning ("Failed to load: %s", e.message);
    }
}

// Call async method
load_data.begin ();
```

### Gio.Task for CPU-bound Work

```vala
// For CPU-heavy work that must run off the main thread
private async string compute_heavy (Cancellable? cancellable) throws Error {
    SourceFunc callback = compute_heavy.callback;
    string result = "";

    new Thread<void> ("compute", () => {
        result = slow_computation ();
        Idle.add ((owned) callback);
    });

    yield;
    return result;
}
```

For more async patterns and cancellation, see `gtk-patterns-reference.md`.

## Actions (Quick Reference)

Actions connect UI to behavior. Define at app level (`app.action`) or window level (`win.action`).

```vala
// In startup - app-level action
protected override void startup () {
    base.startup ();

    var quit_action = new SimpleAction ("quit", null);
    quit_action.activate.connect (() => this.quit ());
    this.add_action (quit_action);
    this.set_accels_for_action ("app.quit", { "<Control>q" });
}

// In window constructor - window-level action
public MyWindow (Gtk.Application app) {
    Object (application: app);

    var save_action = new SimpleAction ("save", null);
    save_action.activate.connect (this.on_save);
    this.add_action (save_action);
    app.set_accels_for_action ("win.save", { "<Control>s" });
}
```

For stateful actions (toggles), parameterized actions, and menu integration, see `gtk-patterns-reference.md`.

## GSettings (Quick Reference)

Persist user preferences with GSettings. Requires a schema file.

```vala
// In app constructor
private Settings settings;

public MyApp () {
    Object (application_id: "com.example.MyApp");
    this.settings = new Settings ("com.example.MyApp");
}

// Read/write values
bool dark = settings.get_boolean ("dark-mode");
settings.set_boolean ("dark-mode", true);

// Bind to widget property (auto-syncs)
settings.bind ("window-width", window, "default-width", SettingsBindFlags.DEFAULT);

// React to changes
settings.changed["dark-mode"].connect ((key) => {
    on_dark_changed ();
});
```

For schema XML format and installation, see `gtk-patterns-reference.md`.

## Meson Build (Quick Reference)

Vala apps use Meson as the build system:

```meson
# meson.build
project('my-app', 'vala', 'c',
  version: '0.1.0',
)

gnome = import('gnome')

dependencies = [
  dependency('gtk4'),
  dependency('libadwaita-1', version: '>= 1.4'),
]

sources = files(
  'src/main.vala',
  'src/window.vala',
  'src/application.vala',
)

executable('my-app', sources,
  dependencies: dependencies,
  install: true,
)
```

### GResource Compilation

```meson
# Compile UI files and icons into GResource
resources = gnome.compile_resources(
  'my-app-resources',
  'data/my-app.gresource.xml',
  c_name: 'my_app',
)

executable('my-app', sources + resources,
  dependencies: dependencies,
  install: true,
)
```

## Debugging (Quick Reference)

```bash
GTK_DEBUG=interactive myapp      # Open GTK Inspector (Ctrl+Shift+D)
G_MESSAGES_DEBUG=all myapp       # Show all debug messages
G_DEBUG=fatal-criticals myapp    # Abort on critical warnings
GSETTINGS_BACKEND=memory myapp   # Test without persisting settings
```

### Vala-Specific Debugging

```bash
# Build with debug symbols
meson setup builddir --buildtype=debug
ninja -C builddir

# GDB with Vala source mapping
G_DEBUG=fatal-criticals gdb --args ./builddir/my-app

# Valgrind for memory leaks (Vala uses reference counting)
valgrind --leak-check=full ./builddir/my-app
```

For full debugging patterns, profiling, and GDB integration, see `gtk-debugging-reference.md`.

## Red Flags - STOP

- Calling UI methods from threads (use `Idle.add` or async)
- Missing `base.startup ()` chain-up
- Signal handlers without disconnect on destroy
- Blocking operations in signal handlers
- Hardcoded paths instead of XDG directories
- Missing application ID or wrong format
- Using `Thread.usleep ()` on main thread
- Using `Gtk.ShortcutsWindow` (deprecated - use `Adw.ShortcutsDialog`)
- Using `Gtk.Spinner` for libadwaita apps (use `Adw.Spinner`)
- Forgetting `Source.REMOVE` return in `Idle.add` callbacks (causes repeated calls)

## Reference Files

| Need | File |
|------|------|
| GObject classes, properties, **signals**, list models, **property bindings**, **factories** | `gtk-gobject-reference.md` |
| Actions, GSettings, Resources, Blueprint, async file ops | `gtk-patterns-reference.md` |
| Desktop file, **AppStream metadata**, Meson, Flatpak, **icons**, **Vala deps** | `gtk-packaging-reference.md` |
| Testing with Vala, **async testing**, **headless/CI testing** | `gtk-testing-reference.md` |
| Internationalization, gettext, **ngettext plurals**, .po files, **Blueprint i18n**, **RTL testing** | `gtk-i18n-reference.md` |
| DBus activation, **interface export**, background services, **Flatpak portals** | `gtk-dbus-reference.md` |
| GTK Inspector, env vars, **profiling**, **memory debugging** | `gtk-debugging-reference.md` |
| UI patterns, widgets, HIG | Use `designing-gnome-ui-vala` skill |

## External References

- [Vala Tutorial](https://wiki.gnome.org/Projects/Vala/Tutorial)
- [Valadoc (API Reference)](https://valadoc.org/)
- [Blueprint docs](https://jwestman.pages.gitlab.gnome.org/blueprint-compiler/)
- [Libadwaita API](https://gnome.pages.gitlab.gnome.org/libadwaita/doc/1-latest/)
- [GTK 4 API](https://docs.gtk.org/gtk4/)
