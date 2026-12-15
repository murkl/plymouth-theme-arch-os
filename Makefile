.PHONY: all theme lint

all: theme

# The images of src/ out of assets/ and the spinner theme of the installed plymouth.
theme:
	assets/build.sh

lint:
	shellcheck assets/*.sh aur/*.sh
