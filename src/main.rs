use gtk::prelude::*;
use gtk4_layer_shell::{KeyboardMode, Layer, LayerShell};

fn main() -> gtk::glib::ExitCode {
    let app = gtk::Application::builder()
        .application_id("io.github.nikstormch.NikkiAppLauncher")
        .build();

    app.connect_activate(|app| {
        let window = gtk::ApplicationWindow::builder()
            .application(app)
            .default_width(600)
            .default_height(100)
            .decorated(false)
            .build();

        window.init_layer_shell();
        window.set_layer(Layer::Overlay);
        window.set_keyboard_mode(KeyboardMode::OnDemand);

        let search = gtk::Entry::builder()
            .placeholder_text("Search applications…")
            .build();

        let key_controller = gtk::EventControllerKey::new();
        let window_for_key = window.clone();
        key_controller.connect_key_pressed(move |_, key, _, _| {
            if key == gtk::gdk::Key::Escape {
                window_for_key.close();
                gtk::glib::Propagation::Stop
            } else {
                gtk::glib::Propagation::Proceed
            }
        });

        window.set_child(Some(&search));
        window.add_controller(key_controller);
        window.present();

        search.grab_focus();
    });

    app.run()
}
