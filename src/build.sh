#!/usr/bin/env bash
# Renders the images of src/theme/ in the colors of its arch-os.plymouth: the
# logo, field, icons and spinner out of the SVGs in src/assets/, the keymap
# labels out of the installed Plymouth, and the end animation.
set -euo pipefail

cd "$(dirname "$0")/.."
out=src/theme

# two-step plays its animations at this many frames per second.
FPS=30
# Without the chunks that carry the time, so a rerun writes the same bytes.
PNG=(-strip -define 'png:exclude-chunks=date,time')

# A color of the theme as rrggbb. Opaque, as the end animation fades into it.
color() {
    local hex
    hex="$(sed -n "s/^$1=0x\([0-9a-f]\{6\}\)ff$/\1/p" "${out}/arch-os.plymouth")"
    if [ -z "$hex" ]; then
        echo "build: ${out}/arch-os.plymouth has no $1=0xrrggbbff" >&2
        exit 1
    fi
    echo "$hex"
}
background="$(color BackgroundStartColor)"
accent="$(color ProgressBarForegroundColor)"
field="$(color ProgressBarBackgroundColor)"
text="$(color ConsoleLogTextColor)"
# No key of two-step holds these.
foreground=eceff4
warning=ebcb8b
# The keyboard layout is secondary to the prompt.
QUIET=.65

svg() {
    rsvg-convert -s <(printf '%s\n' "$2") "src/assets/$1.svg"
}

png() {
    magick png:- "${PNG[@]}" "PNG32:${out}/$1"
}

size() {
    magick identify -format "%$1" "${out}/$2"
}

# The gap from the logo to the field is the logo's height by the golden ratio, the
# spinner sits on the field's centre. two-step centres them on the screen like the
# logo, so each image is padded on top until its content hangs there.
below() {
    magick "${out}/$1" -background none -gravity south \
        -extent "$(size w "$1")x$((logo_h + 2 * GAP + field_h + $(size h "$1")))" "${PNG[@]}" "PNG32:${out}/$1"
}

svg logo "path { fill: #${foreground}; }" | png watermark.png
svg keyboard "path { fill: #${text}; fill-opacity: ${QUIET}; }" | png keyboard.png
svg capslock "path { fill: #${warning}; }" | png capslock.png
logo_h="$(size h watermark.png)"
GAP=$((logo_h * 62 / 100))
# two-step puts a message 10 points under the spinner frame. Padded evenly to
# this height, the frame keeps the message clear of the spinner.
FRAME=56

# two-step draws lock.png left of entry.png, so one field is cut in two. At 5,
# the first bullet sits as far from the left edge as from top and bottom.
LOCK=5
svg field "rect { fill: #${field}; }" |
    magick png:- \( +clone -crop "${LOCK}x+0+0" +repage "${PNG[@]}" -write "PNG32:${out}/lock.png" +delete \) \
        -crop "+${LOCK}+0" +repage "${PNG[@]}" "PNG32:${out}/entry.png"
# two-step centres the bullets in entry.png, so they get its height.
field_h="$(size h entry.png)"
svg bullet "circle { fill: #${foreground}; }" | magick png:- -background none -gravity center \
    -extent "%[w]x${field_h}" "${PNG[@]}" "PNG32:${out}/bullet.png"
below lock.png
below entry.png
below bullet.png

# keymap-render.png has to match the label offsets compiled into this Plymouth.
# Its one grey carries antialiasing in its shades: the mean of its opaque
# pixels becomes the text color, the alpha is dimmed like the icon.
KEYMAP=/usr/share/plymouth/themes/spinner/keymap-render.png
ink="$(magick -quiet "$KEYMAP" -colorspace gray \( -clone 0 -fx 'u.a == 1 ? u.r : 0' \) \
    \( -clone 0 -fx 'u.a == 1' \) -delete 0 -alpha off -format '%[fx:mean] ' info: |
    awk '{ printf "%.4f", $1 / $2 * 100 }')"
magick -quiet "$KEYMAP" -colorspace gray -channel RGB -level "0,${ink}%" -colorspace sRGB \
    +level-colors "black,#${text}" -channel A -evaluate multiply "$QUIET" +channel "${PNG[@]}" "PNG32:${out}/keymap-render.png"

# The arc turns once a second.
rm -f "$out"/throbber-*.png
for ((i = 0; i < FPS; i++)); do
    frame="$(printf 'throbber-%04d.png' "$((i + 1))")"
    svg spinner ".track { stroke: #${field}; } .arc { stroke: #${accent}; transform: rotate($((i * 360 / FPS))deg); }" |
        magick png:- -background none -gravity center -extent "%[w]x${FRAME}" "${PNG[@]}" "PNG32:${out}/${frame}"
    below "$frame"
done

# Each frame is as wide as the logo and as tall as a spinner frame, so it covers
# both. The fade takes half a second.
FRAMES=$((FPS / 2))
width="$(size w watermark.png)"
rgb="$((16#${background:0:2})),$((16#${background:2:2})),$((16#${background:4:2}))"

# The spinner stops on its last frame, which is where the fade picks it up.
frames=("$out"/throbber-*.png)
spinner="${frames[-1]}"
read -r spinner_w height < <(magick identify -format '%w %h\n' "$spinner")

rm -f "$out"/animation-*.png
for ((i = 0; i < FRAMES; i++)); do
    # Smoothstep: it eases out of the splash and into the background.
    alpha="$(awk -v t="$i" -v n="$((FRAMES - 1))" 'BEGIN { t /= n; printf "%.4f", t * t * (3 - 2 * t) }')"
    magick -size "${width}x${height}" xc:none \
        "$spinner" -geometry "+$(((width - spinner_w) / 2))+0" -composite \
        \( -size "${width}x${height}" "xc:rgba(${rgb},${alpha})" \) -composite \
        "${PNG[@]}" "PNG32:$(printf '%s/animation-%04d.png' "$out" "$((i + 1))")"
done
