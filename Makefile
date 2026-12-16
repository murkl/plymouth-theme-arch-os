.PHONY: all build deps lint package publish clean

# The tag a release builds.
VERSION ?=

all: build

build:
	src/build.sh

# The tools of build and lint. Not in the PKGBUILD, as the package installs the
# built images.
deps:
	sudo pacman -S --needed imagemagick librsvg plymouth shellcheck

lint:
	shellcheck src/*.sh aur/*.sh

# The AUR package of the pushed tag VERSION. Read back: it installs src/theme/
# file for file.
package:
	aur/release.sh package "$(VERSION)"
	diff -r dist/aur/root/usr/share/plymouth/themes/arch-os src/theme

publish:
	aur/release.sh publish

clean:
	rm -rf dist
