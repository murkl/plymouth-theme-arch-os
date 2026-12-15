# Contributing

Every change comes back to `main` as one squash commit under its pull request title, in **[Conventional Commits](https://www.conventionalcommits.org)**, as a short phrase a user understands, such as `fix: the spinner fades with the logo`. The release notes list these titles.

## Commands

```
make theme         # images of theme/ out of the SVGs in src/ and the installed plymouth
make lint          # shellcheck
```

```
sudo pacman -S --needed imagemagick librsvg plymouth shellcheck
```

## Rules

- `theme/` is the theme as installed. Its images come from `make theme`, never from an editor
- `keymap-render.png` has to match the installed plymouth, so `make theme` runs after its update
- The Arch OS ISO patches `[boot-up]` and `TitleVerticalAlignment` in `theme/arch-os.plymouth`. Both stay

**Note:** _Nothing is tested automatically. Look at the splash in a virtual machine before a merge._

## Releasing

A version tag on an up-to-date `main` releases. The run publishes the release with the notes GitHub generates, then pushes the AUR package with `AUR_SSH_KEY` of the environment `aur`.

```
git tag 1.1.0 && git push origin 1.1.0
```

- `fix:` raises the patch, `feat:` the minor, `feat!:` the major version
- A Publish that failed runs again with **Re-run failed jobs**. Tags never move, so a fix after a release is a new version
