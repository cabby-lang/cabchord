# CabChord: chord charts written and printed, in Cabby.
#
#   make            cabchord, compiled
#   make check      type- and ownership-check it, and its style
#   make test       its tests (tests/run.sh): its PDFs, and its window run
#                   by a script with no screen, as a computer and as a phone
#   make apk        cabchord.apk, the Android app (Cabby's android/README.md
#                   says what that needs)
#   make install    into $(PREFIX)/bin, with a .desktop file and its icon
#   make uninstall  takes them out again
#
# Needs Cabby 1.119.0 or newer (desktop.share).

CABBY   ?= cabby
PREFIX  ?= /usr/local
SOURCES := $(wildcard src/*.cby)

all: cabchord

cabchord: $(SOURCES)
	$(CABBY) -c src/cabchord.cby -o $@

apk: cabchord.apk

cabchord.apk: $(SOURCES) src/cabchord.png
	$(CABBY) -c src/cabchord.cby --android --app-name CabChord --app-id org.cabby.cabchord -o $@

check:
	$(CABBY) --check src/cabchord.cby
	$(CABBY) --style $(SOURCES)

test: cabchord
	tests/run.sh ./cabchord

install: cabchord
	install -d $(DESTDIR)$(PREFIX)/bin $(DESTDIR)$(PREFIX)/share/applications $(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps
	install -m 755 cabchord $(DESTDIR)$(PREFIX)/bin/cabchord
	install -m 644 cabchord.desktop $(DESTDIR)$(PREFIX)/share/applications/cabchord.desktop
	install -m 644 data/cabchord.svg $(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps/cabchord.svg

uninstall:
	rm -f $(DESTDIR)$(PREFIX)/bin/cabchord $(DESTDIR)$(PREFIX)/share/applications/cabchord.desktop \
		$(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps/cabchord.svg

.PHONY: all apk check test install uninstall clean

clean:
	rm -f cabchord cabchord.apk
	rm -rf shots

# A newer Cabby: the programs built again with it. Each carries Cabby's
# runtime inside it, so a fix in Cabby (a library's, the gui's) reaches a
# program only when it's built again, not when only Cabby is.
CABBY_BUILT := $(firstword $(shell command -v $(CABBY) 2>/dev/null))
cabchord cabchord.apk: $(CABBY_BUILT)
