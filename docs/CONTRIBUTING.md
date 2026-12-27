# Contributing

## Commands

Every task runs through `make`.

| Command | Does |
| --- | --- |
| `make deps` | Installs the build tools |
| `make build` | Renders `src/assets/` into `src/theme/` |
| `make lint` | Checks the scripts |
| `make package VERSION=1.1.0` | Builds the AUR package for a tag |
| `make publish` | Pushes the package to the AUR |

**Note:** _`sudo make install` installs the theme by hand, `sudo make uninstall` removes it again._

## Rules

Every change follows these rules.

- Edit the SVGs in `src/assets/` or the colors in `src/theme/arch-os.plymouth` and `src/build.sh`, then run `make build`. The images in `src/theme/` are never edited by hand
- Run `make build` after a Plymouth update, since `keymap-render.png` comes from the installed Plymouth
- Keep `MessageBelowAnimation=true` in `src/theme/arch-os.plymouth`, the Arch OS ISO shows its boot line as a message

**Note:** _Nothing tests the splash automatically. Check it in a virtual machine before a merge._

## Workflow

Every pull request lands on `main` as one squash commit under its title.

- Titles follow **[Conventional Commits](https://www.conventionalcommits.org)** as a short phrase a user understands, such as `fix: the spinner fades with the logo`
- The release notes list these titles

## Releasing

Push a version tag on an up-to-date `main` to release. The release workflow runs `make package` and `make publish`, then creates the GitHub release with generated notes.

```
git tag 1.1.0 && git push origin 1.1.0
```

- Choose the version by the titles since the last tag: `fix:` raises the patch, `feat:` the minor, `feat!:` the major version
- Restart a failed release with **Re-run failed jobs**
- Tags never move. A fix after a release gets a new version
