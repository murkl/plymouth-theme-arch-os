.PHONY: all build deps lint install uninstall package publish clean

# The tag a release builds.
VERSION ?=
# Plymouth reads themes from /usr/share/plymouth/themes alone.
PREFIX  ?= /usr

all: build

build:
	src/build.sh

# The tools of build and lint. Not in the PKGBUILD, as the package installs the
# built images.
deps:
	sudo pacman -S --needed imagemagick librsvg plymouth shellcheck

lint:
	shellcheck src/*.sh aur/*.sh

install:
	install -Dm644 src/theme/* -t "$(DESTDIR)$(PREFIX)/share/plymouth/themes/arch-os"

uninstall:
	rm -rf "$(DESTDIR)$(PREFIX)/share/plymouth/themes/arch-os"

# The AUR package of the pushed tag VERSION. Read back: it installs src/theme/
# file for file.
package:
	aur/release.sh package "$(VERSION)"
	diff -r dist/aur/root/usr/share/plymouth/themes/arch-os src/theme

publish:
	aur/release.sh publish

clean:
	rm -rf dist
