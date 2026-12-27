# CabChord

Chord charts written and printed, in [Cabby](https://github.com/cabby-lang/cabby), in Cabpatch's look: on a computer and on an Android phone.

You type the song with each chord in square brackets just before the syllable it falls on. CabChord shows it as it will print, and saves it as a PDF.

## Writing a chart

```
{Intro}
| G | C | Em | D |

{Verse 1}
[G]Every morning [C]light comes [G]streaming
[Em]Through the window, [C]soft and [D]low
[G]Like an an[C]gel [G]gently [Em]singing
```

- **A chord** goes in square brackets just before its syllable: `[G]Every`.
- **A chord inside a word** splits the word with a hyphen on the chart: `an[C]gel` prints as "an - gel", and `re[C]mem[D]ber` as "re - mem - ber". The words are spaced out where chords sit close together, so they never run into each other.
- **A section** starts with its name in curly brackets on its own line: `{Verse 1}`, `{Chorus}`, `{Bridge}`. It prints as a bold heading.
- **A line of bars** starts with `|`, with a chord (or nothing) in each bar: `| G | C | Em | D |`.

The song's details are kept in the same file, above the chart:

```
{title: Morning Light}
{composers: Thomas Whalan | Someone Else}
{key: G}
{tempo: 76}
{time: 4/4}
{copyright: © 2026 Thomas Whalan}
{copyright: All rights reserved.}
{columns: 2}
```

CabChord can open ChordPro files too. It reads their `{t:}`, `{st:}`, `{start_of_verse: …}`, `{start_of_chorus}` and `{comment: …}` directives.

## The printed chart

- On page one: the title at the top left, the composers under it in small grey letters, then the key, tempo and time ("Key - G | Tempo - 76 | Time - 4/4").
- On the pages after it: a small running title (the song's title, with the key at the right).
- Section headings in bold capitals, and chords in bold over the words.
- **One column or two**, as you choose for each song. A section is never split between columns or pages.
- The copyright centred at the very foot of the last page.
- "1 of 2", "2 of 2" at the foot of each page when there's more than one.

The PDF is A4 and uses Helvetica, which every PDF reader has.

## On a computer

The song's details and its chart are on the left, and the pages are on the right, updating as you type.

- **Chord**, **Section** and **Bars** put in `[ ]`, `{ }` or `| ` at the caret (or around what's chosen).
- **Transpose** − and + move every chord, and the key, a semitone at a time. Sharps or flats follow the new key (G up 3 is B♭, with E♭ rather than D♯). The transposed chords are what show and print; the file keeps the chords as you wrote them.
- **Columns**: One or Two.
- **New**, **Open**, **Save**, **Export PDF**, **Print**.
- **Keys**: Ctrl+N, Ctrl+O, Ctrl+S (Ctrl+Shift+S to save as), Ctrl+E to export, Ctrl+P to print; Ctrl+Z and Ctrl+Y; Ctrl+[ for a chord's brackets, Ctrl+] for a section's.

`cabchord --pdf song.chord song.pdf` makes a song's PDF with no window. A number after it transposes the chords by that many semitones.

## On a phone

- **Songs**: every song, A to Z, with its key, tempo, time and page count. Search finds songs by title, **New chart** starts one, and holding a song deletes it. Songs are kept in the app's own folder and saved as you type.
- **Write**: the chart, in big letters. A **chord bar** sits over the keyboard, with the song's chords plus `[ ]`, `{ }` and `|`. Tap one to put it in at the caret, so there's no hunting for square brackets.
- **Chart**: the pages exactly as they print. Pinch to zoom, swipe (or tap "1 of 2") for the next page, transpose with − and +, and switch between one and two columns. **Share PDF** hands the PDF to Android's share sheet (email, messages, Drive, a printer).
- **Song details**: title, composers, key, tempo, time, copyright, and the two-columns switch.

## Building it

It needs Cabby 1.119.0 or newer (`desktop.share`).

```sh
make                         # cabchord, for a computer
make apk                     # cabchord.apk: put it on the phone
adb install -r cabchord.apk
```

`make check` checks it, and `make test` runs its tests (`tests/run.sh`). The tests check its PDFs, then run its window from a script with no screen, as a computer and as a phone. CI also runs it in Android's emulator.

`CABBY_GUI_PHONE=390x844 ./cabchord` shows the phone's screens on a computer.

## Licence

MIT: see LICENSE.
