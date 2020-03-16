class ProxyIcon : Object {
	StatusNotifierItem service;
	internal Gtk.StatusIcon icon;

	public ProxyIcon(string service) throws IOError {
		this.service = Bus.get_proxy_sync(BusType.SESSION, service, "/StatusNotifierItem");
		icon = new Gtk.StatusIcon();
		set_pixmap(this.service.icon_pixmap);
	}

	void set_pixmap(IconPixmap[] pixmaps) {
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
}
