struct IconPixmap {
	int32 width;
	int32 height;
	uint8[] data;
}

[DBus (name = "org.kde.StatusNotifierItem")]
interface StatusNotifierItem : Object {
	public const string OBJECT = "/StatusNotifierItem";

	// Properties
	public abstract string title { owned get; }
	public abstract IconPixmap[] icon_pixmap { owned get; }
	public abstract ObjectPath menu { owned get; }

	// Methods
	public abstract void activate(int x, int y);
	public abstract void context_menu(int x, int y);

	// Signals
	public abstract signal void new_icon();
}
