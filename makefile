PKG = gtk+-3.0 gio-2.0
SRC = src/*.vala version.vala

PREFIX ?= /usr
BINDIR ?= /bin

PKG := $(foreach pkg, $(PKG), --pkg $(pkg))

snixembed: $(SRC)
	valac -o $@ $(VFLAGS) $(PKG) $(SRC)

version.vala: .git/HEAD .git/index
	echo "const string VERSION = \"$(shell git describe --always --tags --dirty)\";" > $@

doc: $(SRC)
	valadoc --force -o $@ --internal --private --package-name snixembed $(SRC) $(PKG)

clean:
	rm -rf src/*.c version.vala snixembed doc

install: snixembed
	install -Dm755 snixembed $(DESTDIR)$(PREFIX)$(BINDIR)/snixembed

uninstall:
	rm -f $(DESTDIR)$(PREFIX)$(BINDIR)/snixembed

.PHONY: clean install uninstall
