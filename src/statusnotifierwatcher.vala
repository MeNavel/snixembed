[DBus (name = "org.kde.StatusNotifierWatcher")]
public class StatusNotifierWatcher : Object {
	// Methods
	public void register_status_notifier_item(string service) {
		status_notifier_item_registered(service);
		stdout.printf("Registered %s\n", service);
	}

	public void register_status_notifier_host(string service) {
		// We probably don't have to anything here, as we just proxy
	}

	// Properties
	public string[] registered_status_notifier_items { get; }
	public bool is_status_notifier_host_registered { get { return true; } }

	// This property is undocumented yet KDE does it
	public int protocol_version { get { return 0; } }

	// Signals
	public signal bool status_notifier_item_registered(string service);
	public signal bool status_notifier_item_unregistered(string service);
	public signal bool status_notifier_host_registered();
}
