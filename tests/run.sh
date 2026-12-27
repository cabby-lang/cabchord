#!/bin/sh
# CabChord's tests:
#
#   a song's PDF, made with no window (cabchord --pdf): its pages, its
#   title, a chord inside a word splitting it ("an - gel"), the copyright,
#   "1 of 2"; transposed (G up 3: B flat, with flats); in two columns, one
#   page;
#   its window on a computer, run by a script with no screen: a song
#   opened, two columns chosen, a chord's brackets put in and typed into,
#   the details typed, saved; and as a phone: a new chart, its title
#   typed, a chord from the chord bar, its pages, transposed, shared, and
#   the songs listed.
#
#   tests/run.sh ./cabchord [where-to-put-the-pictures]
set -u
EXE=${1:-./cabchord}
case $EXE in /*) ;; *) EXE=$PWD/$EXE ;; esac
SHOTS=${2:-}
HERE=$(cd "$(dirname "$0")" && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
fails=0
fail() { echo "FAIL: $*"; [ -f "$WORK/out" ] && { echo "--- what it said"; cat "$WORK/out"; }; fails=$((fails + 1)); }
ok() { echo "ok   $*"; }
shot() { [ -n "$SHOTS" ] && echo "shot $SHOTS/$1.png;" || true; }
said() { grep -qx -- "$1" "$WORK/out"; }
has() { grep -qF -- "$1" "$2"; }
export CABCHORD_TELL=1 LANG=C.UTF-8 SDL_VIDEO_DRIVER=${SDL_VIDEO_DRIVER:-offscreen}
export HOME="$WORK/home" XDG_CONFIG_HOME="$WORK/home/.config" XDG_DATA_HOME="$WORK/home/.local/share"
export CABBY_SHARER=true
mkdir -p "$HOME"
SONG=$HERE/songs/morning-light.chord

# ---- the PDF, with no window
"$EXE" --pdf "$SONG" "$WORK/song.pdf" >"$WORK/out" 2>&1 || fail "--pdf"
said "$WORK/song.pdf: 2 pages" || fail "two pages"
P=$WORK/song.pdf
head -c 8 "$P" | grep -q "%PDF-1.4" || fail "a PDF"
has "(Morning Light) Tj" "$P" || fail "its title"
has "(Like an an - ) Tj" "$P" && has "(gel ) Tj" "$P" || fail "an[C]gel: \"an - gel\""
has "re - ) Tj" "$P" && has "(mem - ) Tj" "$P" || fail "re[C]mem[D]ber: \"re - mem - ber\""
has "(\\251 2026 Thomas Whalan | [YOUR PUBLISHER]) Tj" "$P" || fail "the copyright, its sign as Latin-1"
has "(1 of 2) Tj" "$P" && has "(2 of 2) Tj" "$P" || fail "1 of 2, 2 of 2"
has "(Key - G | Tempo - 76 | Time - 4/4) Tj" "$P" || fail "the key, tempo and time"
has "(VERSE 1) Tj" "$P" || fail "a section's heading, in capitals"
# (the cross-reference table's places: each object where it says)
python3 - "$P" <<'PY' || fail "its objects where the table says"
import re, sys
b = open(sys.argv[1], 'rb').read()
x = int(re.search(rb'startxref\n(\d+)', b).group(1))
assert b[x:x+4] == b'xref'
offs = re.findall(rb'(\d{10}) 00000 n', b)
for i, o in enumerate(offs):
    assert b[int(o):].startswith(str(i + 1).encode() + b' 0 obj'), i
PY
ok "a song's PDF: its pages, hyphens, copyright and page numbers"

"$EXE" --pdf "$SONG" "$WORK/up3.pdf" 3 >"$WORK/out" 2>&1 || fail "--pdf, transposed"
has "(Key - Bb | Tempo - 76 | Time - 4/4) Tj" "$WORK/up3.pdf" || fail "G up 3: Bb"
has "(Eb) Tj" "$WORK/up3.pdf" && ! has "(D#) Tj" "$WORK/up3.pdf" || fail "flats in Bb (Eb, not D#)"
{ echo "{columns: 2}"; cat "$SONG"; } >"$WORK/two.chord"
"$EXE" --pdf "$WORK/two.chord" "$WORK/two.pdf" >"$WORK/out" 2>&1 || fail "--pdf, two columns"
said "$WORK/two.pdf: 1 pages" || fail "two columns: one page"
! has "(1 of 1)" "$WORK/two.pdf" || fail "no page numbers on one page"
ok "transposed, with flats; two columns on one page"

# ---- on a computer
cp "$SONG" "$WORK/mine.chord"
run() { CABBY_GUI_SCRIPT="wait 100; $1 close" timeout 60 "$EXE" "$WORK/mine.chord" >"$WORK/out" 2>&1 || fail "the window: $1"; }
run "$(shot computer) press 1 1226 75; wait 100; $(shot two-columns) press 1 300 470; key end; press 1 220 348; text Am; key ctrl+s; wait 100;"
said "opened $WORK/mine.chord, pages 2" || fail "opened: two pages"
said "columns 2" && said "pages 1" || fail "Two: one page"
said "saved $WORK/mine.chord" || fail "Ctrl+S: saved"
has "{columns: 2}" "$WORK/mine.chord" || fail "two columns, saved with it"
has "[Am]" "$WORK/mine.chord" || fail "Chord: [ ] put in, Am typed in it: $(grep -n Am "$WORK/mine.chord")"
ok "a song opened, two columns, a chord put in, saved"

run "press 1 200 102; key end; text  Again; press 1 60 287; key end; key enter; text Second line; key ctrl+s; wait 100;"
has "{title: Morning Light Again}" "$WORK/mine.chord" || fail "the title typed"
has "{copyright: Second line}" "$WORK/mine.chord" || fail "a copyright line added"
ok "the details typed, and saved"

# what's chosen in a detail: Ctrl+A and typed over (the title); Shift+Home
# and Ctrl+X (the composers: cut); a double click, a word (the key's)
cp "$SONG" "$WORK/mine.chord"
run "press 1 200 102; key ctrl+a; text Evening Light; press 1 200 164; key end; key shift+home; key ctrl+x; text Anon; double 1 40 226; text A; $(shot details-chosen) key ctrl+s; wait 100;"
has "{title: Evening Light}" "$WORK/mine.chord" || fail "Ctrl+A in the title, typed over: $(grep title "$WORK/mine.chord")"
has "{composers: Anon}" "$WORK/mine.chord" || fail "Shift+Home, Ctrl+X, typed: $(grep composers "$WORK/mine.chord")"
has "{key: A}" "$WORK/mine.chord" || fail "a double click on the key, typed over: $(grep key "$WORK/mine.chord")"
ok "details: chosen with Ctrl+A, Shift and a double click; cut, typed over"

# chosen with the mouse: dragged across the start of the title, typed over
cp "$SONG" "$WORK/mine.chord"
run "press 1 22 102; drag 1 84 102; release 1 84 102; text Late; key ctrl+s; wait 100;"
has "{title: Late Light}" "$WORK/mine.chord" || fail "the title's first word dragged across, typed over: $(grep title "$WORK/mine.chord")"
ok "details: chosen with the mouse"

# ---- as a phone
prun() { CABBY_GUI_PHONE=390x844 CABBY_GUI_SCRIPT="wait 100; $1 close" timeout 60 "$EXE" >"$WORK/out" 2>&1 || fail "the phone: $1"; }
prun "$(shot phone-songs) press 1 300 780; wait 100; key S; key u; key n; key r; key i; key s; key e; $(shot phone-details) press 1 340 36; wait 100; press 1 200 300; press 1 34 806; wait 50; $(shot phone-write) press 1 290 98; wait 100; $(shot phone-chart) press 1 218 726; wait 50; press 1 200 794; wait 50; press 1 30 36; wait 100; $(shot phone-songs-after)"
said "screen songs, songs 0" || fail "no songs, to begin with"
said "screen details" || fail "New chart: its details"
said "screen write, Sunrise" || fail "its title typed: Sunrise"
said "chip G" || fail "the chord bar: G"
said "screen chart" || fail "Chart: its pages"
said "transpose 1" || fail "+: up one"
grep -qE "^sharing .*/CabChord/shared/Sunrise.pdf$" "$WORK/out" || fail "Share PDF"
said "screen songs, songs 1" || fail "back: the song listed"
SAVED=$(ls "$XDG_DATA_HOME"/CabChord/songs/*.chord 2>/dev/null | head -1)
[ -n "$SAVED" ] && has "{title: Sunrise}" "$SAVED" || fail "kept as it was typed"
has "[G]" "$SAVED" || fail "the chord from the bar, kept"
ok "a phone: a new chart, a chord from the bar, its pages, shared, listed"

prun "press 1 200 230; wait 100; key escape; wait 100; key escape; wait 100;"
said "screen write, Sunrise" || fail "the song, tapped: open"
ok "a phone: a song opened from the list, and back"

echo
[ $fails -eq 0 ] && echo "all passed" || echo "$fails failed"
exit $((fails > 0))
