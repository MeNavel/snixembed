class ProxyServer : Object {
	StatusNotifierWatcher watcher;
	HashTable<string, ProxyIcon> icons;

	public ProxyServer() {
		icons = new HashTable<string, ProxyIcon>(str_hash, str_equal);
	}

	public void start() {
		// Register watcher
		Bus.own_name(BusType.SESSION, "org.kde.StatusNotifierWatcher",
				BusNameOwnerFlags.NONE, on_bus_acquired_watcher, () => { },
				() => {
					stderr.printf("error: could not acquire watcher name\n");
					Process.exit(1);
				});
	}

	bool on_item_registered(string service) {
		Bus.watch_name(BusType.SESSION, service, BusNameWatcherFlags.NONE, on_item_appeared, on_item_vanished);
		return true;
	}

	void on_item_appeared(DBusConnection conn, string service, string name_owner) {
		stdout.printf("%s appeared\n", service);
		try {
			var icon = new ProxyIcon(service);
			icons.insert(service, icon);
		} catch (IOError e) {
			stderr.printf("error: %s\n", e.message);
		}
	}

	void on_item_vanished(DBusConnection conn, string service) {
		stdout.printf("%s vanished\n", service);
		icons.remove(service);
	}

	void on_bus_acquired_watcher(DBusConnection conn) {
		try {
			watcher = new StatusNotifierWatcher();
			watcher.status_notifier_item_registered.connect(on_item_registered);
			conn.register_object("/StatusNotifierWatcher", watcher);
		} catch (IOError e) {
			stderr.printf("could not register watcher service\n");
		}
	}
}
