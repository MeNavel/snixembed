class ProxyIcon : Object {
    StatusNotifierItem item;
    Gtk.StatusIcon icon;
    // if pixmaps != null then we are in pixmap mode
    // TODO: maybe replace with bool/enum if the proxy already caches pixmaps?
    IconPixmap[] pixmaps = null;
    DbusmenuGtk.Menu menu;

    public ProxyIcon(string name, string object) throws IOError {
        init.begin(name, object);
    }

    async void init(string name, string object) {
        try {
            item = yield Bus.get_proxy(BusType.SESSION, name, object, DBusProxyFlags.NONE, null);
        } catch (IOError e) {
            stderr.printf("error: cannot proxy %s: %s\n", name, e.message);
            return;
        }
        icon = new Gtk.StatusIcon();

        item.changed.connect(property => {
            switch(property) {
            case "tool-tip": set_tooltip(); break;
            }
        });
        item.icon_changed.connect(set_icon);

        set_icon();
        icon.set_name(item.id); // MUST be called after an icon is set due to Gdk internals
        set_tooltip();

        if (item.menu != null) {
            stdout.printf("%s set menu: %s\n", name, item.menu);
            menu = new DbusmenuGtk.Menu(name, item.menu);
        }

        icon.activate.connect(() => {
            try {
                item.activate(0, 0); // TODO: consider smarter coordinate hints
            } catch (Error e) {
                warning("%s", e.message);
            }
        });
        icon.button_press_event.connect(on_button_press);
        icon.scroll_event.connect(on_scroll);
        icon.size_changed.connect(set_icon_pixmap);
    }

    bool on_button_press(Gdk.EventButton event) {
        if (event.button == 3) {
            if (menu != null) {
                menu.popup_at_pointer(event);
                return true;
            }

            try {
                item.context_menu((int)event.x_root, (int)event.y_root);
            } catch (Error e) {
                warning("%s", e.message);
            }
            return true;
        }
        return false;
    }

    bool on_scroll(Gdk.EventScroll event) {
        try {
            switch(event.direction) {
                case Gdk.ScrollDirection.SMOOTH:
                     // It seems that we can safely ignore this
                     break;
                case Gdk.ScrollDirection.DOWN:
                case Gdk.ScrollDirection.UP:
                     item.scroll((int)event.delta_y, "vertical");
                     break;
                case Gdk.ScrollDirection.LEFT:
                case Gdk.ScrollDirection.RIGHT:
                     item.scroll((int)event.delta_x, "horizontal");
                     break;
                default: stderr.printf("unsupported scrolling event\n");
                     break;
            }
        } catch (Error e) {
            warning("%s", e.message);
        }
        return true;
    }

    void set_icon() {
        var name = item.icon_name;
        pixmaps = null;

        if (name != null && name != "") {
            /* Some apps wrongly set a filename for name, relying on this
             * undefined behavior. Since StatusIcon.set_from_file gives no
             * feedback, this check and race is about the best we can do. */
            if (name.contains("/") && FileUtils.test(name, FileTest.EXISTS)) {
                icon.set_from_file(name);
                return;
            }

            var theme = Gtk.IconTheme.get_for_screen(icon.screen);
            var path = item.icon_theme_path;
            if (path != null) {
                string[] paths;
                theme.get_search_path(out paths);
                if (!(path in paths)) {
                    theme.append_search_path(path);
                }
            }
            if (!theme.rescan_if_needed() && !theme.has_icon(name)) {
                /* Forcibly trigger a rescan in case the icon file was added
                 * after the theme has been scanned (new files don't change
                 * mtime if they're in a subdirectory). */
                string[] paths;
                theme.get_search_path(out paths);
                theme.set_search_path(paths);
            }

            set_icon_name(name);
            if (theme.has_icon(name)) {
                return;
            }
        }

        pixmaps = item.icon_pixmap;
        set_icon_pixmap();
    }

    void set_icon_name(string name) {
        icon.set_from_icon_name(name);
    }

    IconPixmap? choose_best_pixmap() {
        if (pixmaps == null || pixmaps.length == 0) return null;
        if (icon.get_size() <= 0) return pixmaps[0];

        var pixmap = pixmaps[0];
        var target_height = icon.get_size();

        // select the smallest pixmap >= target size, or else the largest
        foreach (var newpm in pixmaps) {
            if ( (pixmap.height < target_height && pixmap.height < newpm.height)
                || (pixmap.height > newpm.height && newpm.height >= target_height) )
            { pixmap = newpm; }
        }
        return pixmap;
    }

    Gdk.Pixbuf? pixbuf_from_data(IconPixmap? pixmap) {
        if (pixmap == null || pixmap.width == 0 || pixmap.height == 0) return null;
        uint8[] data = new uint8[ pixmap.width * pixmap.height * 4 ];

        // Convert from ARGB to RGBA
        for (int i = 0; i < data.length; i += 3) {
            data[i] = pixmap.data[i + 1];
            data[i + 1] = pixmap.data[i + 2];
            data[i + 2] = pixmap.data[i + 3];
            data[i + 3] = pixmap.data[i]; // alpha
        }

        return new Gdk.Pixbuf.from_data(data, Gdk.Colorspace.RGB,
                true, 8, pixmap.width, pixmap.height, pixmap.width * 4);
    }

    Gdk.Pixbuf? scale_pixbuf(Gdk.Pixbuf pixbuf) {
        if (pixbuf == null || icon.get_size() <= 0) return pixbuf;
        if (pixbuf.get_height() == 0 || pixbuf.get_width() == 0) return null;
        if (pixbuf.get_height() == icon.get_size()) return pixbuf;

        // read the image height and use it to calculate the width
        var height = icon.get_size();
        var width = pixbuf.get_width() * height / pixbuf.get_height();

        return pixbuf.scale_simple(width, height, Gdk.InterpType.BILINEAR);
    }

    bool set_icon_pixmap() {
        if (pixmaps == null) return false;
        var pixmap = choose_best_pixmap();
        var pixbuf = pixbuf_from_data(pixmap);
        pixbuf = scale_pixbuf(pixbuf);
        if (pixbuf != null) {
            icon.set_from_pixbuf(pixbuf);
            return true;
        }
        return false;
    }

    void set_tooltip() {
        var tooltip = item.tool_tip;
        string title = tooltip.title;
        string text = tooltip.text;

        if (text != null && text != "") {
            title += @"\n$(tooltip.text)";
        }
        icon.set_tooltip_markup(title);
    }
}
