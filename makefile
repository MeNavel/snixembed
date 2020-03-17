PKG = gtk+-3.0 gio-2.0
SRC = src/*.vala

PKG := $(foreach pkg, $(PKG), --pkg $(pkg))

snixembed: $(SRC)
	valac -o snixembed $(VFLAGS) $(PKG) $(SRC)

doc: $(SRC)
	valadoc --force -o doc --internal --private --package-name snixembed $(SRC) $(PKG)

clean:
	rm -rf src/*.c snixembed doc
