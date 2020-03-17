[DBus (name = "org.kde.StatusNotifierWatcher")]
public class StatusNotifierWatcher : Object {
	public const string NAME = "org.kde.StatusNotifierWatcher";
	public const string OBJECT = "/StatusNotifierWatcher";

	// Methods
	public void register_status_notifier_item(string service) {
		watchers[service] = Bus.watch_name(BusType.SESSION, service, BusNameWatcherFlags.NONE,
				(conn, item, owner) => status_notifier_item_registered(item),
				(conn, item) => {
					Bus.unwatch_name(watchers[service]);
					watchers.remove(service);
					status_notifier_item_unregistered(item);
				});
	}

	public void register_status_notifier_host(string service) {
		// We probably don't have to anything here, as we just proxy
	}

	// Properties
	public string[] registered_status_notifier_items { get; }
	public bool is_status_notifier_host_registered { get { return true; } }

	// This property is undocumented yet KDE implements it
	public int protocol_version { get { return 0; } }

	// Signals
	public signal bool status_notifier_item_registered(string service);
	public signal bool status_notifier_item_unregistered(string service);
	public signal bool status_notifier_host_registered();

	// Internal
	HashTable<string, uint> watchers;
	construct {
		watchers = new HashTable<string, uint>(str_hash, str_equal);
	}
}
