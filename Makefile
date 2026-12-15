.PHONY: all theme lint

all: theme

# src/ out of art/ and the spinner theme of the installed plymouth.
theme:
	tools/assets.sh src

lint:
	shellcheck tools/*.sh
