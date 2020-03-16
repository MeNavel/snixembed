int main(string[] args) {
	Gtk.init(ref args);

	var server = new ProxyServer();
	server.start();

	Gtk.main();
	return 0;
}
