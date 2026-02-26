namespace HelloGtkVala {

    public class Application : Adw.Application {

        public Application () {
            Object (
                application_id: "com.example.HelloGtkVala",
                flags: ApplicationFlags.DEFAULT_FLAGS
            );
        }

        public override void startup () {
            base.startup ();

            Gtk.IconTheme.get_for_display (Gdk.Display.get_default ())
                .add_resource_path ("/com/example/HelloGtkVala/icons");

            ActionEntry[] action_entries = {
                { "about", this.on_about_action },
                { "quit", this.quit }
            };
            this.add_action_entries (action_entries, this);
            this.set_accels_for_action ("app.quit", { "<primary>q" });
        }

        public override void activate () {
            base.activate ();

            var win = this.active_window;
            if (win == null) {
                win = new HelloGtkVala.Window (this);
            }
            win.present ();
        }

        private void on_about_action () {
            var about = new Adw.AboutDialog () {
                application_name = "Hello GTK Vala",
                application_icon = "com.example.HelloGtkVala",
                developer_name = "Developer",
                version = "0.1.0",
                developers = { "Developer" },
                copyright = "© 2026 Developer"
            };

            about.present (this.active_window);
        }
    }
}
