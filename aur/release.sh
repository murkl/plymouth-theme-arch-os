#!/usr/bin/env bash
# The AUR package out of aur/, built and pushed by the release. Runs as root in
# its container, in the checkout.
#
#   aur/release.sh build <version>
#   aur/release.sh push     with AUR_SSH_KEY
set -euo pipefail

name=plymouth-theme-arch-os
out=target/package
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

# aur/PKGBUILD stamped for the tag's source tarball, its .SRCINFO, and the
# package. makepkg refuses root. Read back: the package installs theme/ file for
# file.
build() {
    local version="$1" tarball sum
    tarball="${out}/${name}-${version}.tar.gz"
    mkdir -p "$out"
    curl --proto '=https' --proto-redir '=https' -fsSL -o "$tarball" \
        "https://github.com/murkl/${name}/archive/refs/tags/${version}.tar.gz"
    sum="$(sha256sum "$tarball")"
    sed -e "s/{{VERSION}}/${version}/" -e "s/{{SHA256}}/${sum%% *}/" aur/PKGBUILD >"${out}/PKGBUILD"
    id builder >/dev/null 2>&1 || useradd --create-home builder
    chown -R builder "$out"
    runuser -u builder -- makepkg --dir "$out" --printsrcinfo >"${work}/.SRCINFO"
    cp "${work}/.SRCINFO" "$out"
    runuser -u builder -- makepkg --dir "$out" --nodeps --noconfirm
    bsdtar -xf "$out"/*.pkg.tar.zst -C "$work"
    diff -r "${work}/usr/share/plymouth/themes/arch-os" theme
}

# The built package in place of what the AUR has. The host key is the one whose
# fingerprint https://aur.archlinux.org names.
push() {
    local version
    out="$(realpath "$out")"
    version="$(sed -n 's/^\tpkgver = //p' "${out}/.SRCINFO")"
    (umask 077 && printf '%s\n' "$AUR_SSH_KEY" >"${work}/key")
    echo 'aur.archlinux.org ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEuBKrPzbawxA/k2g6NcyV5jmqwJ2s+zpgZGZ7tpLIcN' >"${work}/known_hosts"
    export GIT_SSH_COMMAND="ssh -i ${work}/key -o IdentitiesOnly=yes -o UserKnownHostsFile=${work}/known_hosts -o StrictHostKeyChecking=yes"
    git clone --quiet "ssh://aur@aur.archlinux.org/${name}.git" "${work}/repo"
    cd "${work}/repo"
    # What is there goes first, so a file the release no longer has goes with it.
    git rm -q -r --ignore-unmatch -- .
    cp "${out}/PKGBUILD" "${out}/.SRCINFO" .
    git add -A
    if git diff --cached --quiet; then
        echo "aur: ${name} ${version} is there already"
        return
    fi
    git -c user.name=murkl -c user.email=murkl@users.noreply.github.com commit --quiet -m "$version"
    git push --quiet origin HEAD:master
}

"$@"
