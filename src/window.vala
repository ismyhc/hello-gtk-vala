namespace HelloGtkVala {

    [GtkTemplate (ui = "/com/example/HelloGtkVala/window.ui")]
    public class Window : Adw.ApplicationWindow {

        [GtkChild]
        private unowned Gtk.Label label;

        private Settings settings;

        public Window (Gtk.Application app) {
            Object (application: app);
        }

        construct {
            this.settings = new Settings ("com.example.HelloGtkVala");

            this.settings.bind ("window-width", this, "default-width", SettingsBindFlags.DEFAULT);
            this.settings.bind ("window-height", this, "default-height", SettingsBindFlags.DEFAULT);
            this.settings.bind ("window-maximized", this, "maximized", SettingsBindFlags.DEFAULT);
        }
    }
}
