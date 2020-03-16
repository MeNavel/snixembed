struct IconPixmap {
	int32 width;
	int32 height;
	uint8[] data;
}

[DBus (name = "org.kde.StatusNotifierItem")]
interface StatusNotifierItem : Object {
	public abstract string title { owned get; }
	public abstract IconPixmap[] icon_pixmap { owned get; }
}
