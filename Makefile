.PHONY: all theme lint

all: theme

# The images of theme/ out of the SVGs in src/ and the installed plymouth.
theme:
	src/render.sh

lint:
	shellcheck src/*.sh aur/*.sh
