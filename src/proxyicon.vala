class ProxyIcon : Object {
	StatusNotifierItem item;
	Gtk.StatusIcon icon;
	DbusmenuGtk.Menu menu;

	public ProxyIcon(string service) throws IOError {
		item = Bus.get_proxy_sync(BusType.SESSION, service, StatusNotifierItem.OBJECT, DBusProxyFlags.DO_NOT_LOAD_PROPERTIES);
		icon = new Gtk.StatusIcon();

		item.new_icon.connect(set_icon);
		set_icon();

		item.new_tool_tip.connect(set_tooltip);
		set_tooltip();

		if (item.menu != null) {
			stdout.printf("%s set menu: %s\n", service, item.menu);
			menu = new DbusmenuGtk.Menu(service, item.menu);
		}

		icon.activate.connect(() => item.activate(0, 0)); // TODO: consider smarter coordinate hints
		icon.button_press_event.connect(on_button_press);
	}

	bool on_button_press(Gdk.EventButton event) {
		if (event.button == 3) {
			if (menu != null) {
				menu.popup_at_pointer(event);
				return true;
			}

			item.context_menu((int)event.x_root, (int)event.y_root);
			return true;
		}
		return false;
	}

	void set_icon() {
		var name = item.icon_name;
		if (name != null && Gtk.IconTheme.get_default().has_icon(name)) {
			set_icon_name(name);
			return;
		}

		set_icon_pixmap(item.icon_pixmap);
	}

	void set_icon_name(string name) {
		icon.set_from_icon_name(name);
	}

	void set_icon_pixmap(IconPixmap[] pixmaps) {
		var pixmap = pixmaps[0]; // TODO: choose the best one

		// Convert from ARGB to RGBA
		for (int i = 0; i < pixmap.width * pixmap.height * 4; i += 3) {
			var alpha = pixmap.data[i];
			pixmap.data[i] = pixmap.data[i + 1];
			pixmap.data[i + 1] = pixmap.data[i + 2];
			pixmap.data[i + 2] = pixmap.data[i + 3];
			pixmap.data[i + 3] = alpha;
		}

		var pixbuf = new Gdk.Pixbuf.from_data(pixmap.data, Gdk.Colorspace.RGB, true, 8, pixmap.width, pixmap.height, pixmap.width * 4);
		icon.set_from_pixbuf(pixbuf);
	}

	void set_tooltip() {
		var tooltip = item.tool_tip;
		string text = tooltip.title;
		if (tooltip.text != "") {
			text += @"\n$(tooltip.text)";
		}
		icon.set_tooltip_markup(item.tool_tip.title);
	}
}
