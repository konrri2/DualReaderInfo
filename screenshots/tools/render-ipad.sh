#!/bin/zsh
# Renders the captioned iPad screenshots from the *-raw.png captures for the
# App Store Connect iPad 13" slot: 2752 × 2064 landscape, 2064 × 2752 portrait.
# Raw captures come from the iPad Pro 13-inch (M5) simulator at that size.
set -e
cd "${0:A:h}/../ipad"
LW=2752 LH=2064   # landscape canvas
PW=2064 PH=2752   # portrait canvas
bin=$(mktemp -d)
for s in frame ipad; do swiftc -O ../tools/$s.swift -o $bin/$s 2>/dev/null; done

# Single screens (frame.swift keeps the raw capture's size).
$bin/frame 01-two-books-raw.png  01-two-books.png  "Two languages, side by side"
$bin/frame 02-tts-raw.png        02-ai-voice.png   "Free AI voices, right on your device"
$bin/frame 03-rsvp-raw.png       03-rsvp.png       "Speed-read word by word, in place"
$bin/frame 04-themes-raw.png     04-themes.png     "Dark themes and the OpenDyslexic font"
$bin/frame 05-full-screen-raw.png 05-full-screen.png "One book, full screen"
$bin/frame L-actions-white-raw.png 06-word-actions.png "Tap a word to listen, translate or bookmark"
$bin/frame M-search-raw.png      07-search.png     "Search both books at once"
$bin/frame L-scrolled-navy-raw.png 08-scrolled-navy.png "Scroll, and the controls step aside"
$bin/frame L-scrolled-black-raw.png 09-scrolled-black.png "Just the two books, nothing else"
$bin/frame P-two-books-raw.png   10-portrait-two-books.png "Stacked when you hold it upright"

# Comparisons.
$bin/ipad 11-theme-split.png $LW $LH split "Pick the colours you like" \
  06-theme-a-raw.png "Sand" 06-theme-b-raw.png "Navy"
$bin/ipad 12-listen-or-read.png $LW $LH pair "Listen or speed-read" \
  02-tts-raw.png "AI voice" 03-rsvp-raw.png "Word by word"
$bin/ipad 13-controls-hide.png $LW $LH pair "Controls only when you want them" \
  L-bars-sand-raw.png "Tap to show" L-scrolled-sand-raw.png "Scroll to hide"
$bin/ipad 14-day-night.png $LW $LH pair "Day or night" \
  L-scrolled-white-raw.png "White" L-scrolled-black-raw.png "Black"
$bin/ipad 15-orientations.png $LW $LH mixed "Side by side or stacked" \
  01-two-books-raw.png "Landscape" P-two-books-raw.png "Portrait"
$bin/ipad 16-dyslexia-font.png $LW $LH pair "A font made for dyslexia" \
  L-bars-navy-raw.png "System" 04-themes-raw.png "OpenDyslexic"

# Menus.
$bin/frame M-chapters-raw.png    17-menu-chapters.png   "Jump to any chapter"
$bin/frame M-appearance-full-raw.png 18-menu-appearance.png "Text size, fonts and themes"
$bin/frame M-voices-raw.png      19-menu-voices.png     "Voices in many languages"
$bin/frame M-library-raw.png     20-menu-library.png    "A book for each side"
$bin/ipad 21-menus-appearance-chapters.png $LW $LH duo "Everything one tap away" \
  M-appearance-full-raw.png "Appearance" M-chapters-raw.png "Chapters"
$bin/ipad 22-menus-library-voices.png $LW $LH duo "Pick a book, pick a voice" \
  M-library-raw.png "Library" M-voices-raw.png "Voices"

# Portrait canvas.
$bin/ipad 23-portrait-stack.png $PW $PH stack "Listen or speed-read" \
  02-tts-raw.png "AI voice" 03-rsvp-raw.png "Word by word"
$bin/ipad 24-portrait-themes.png $PW $PH stack "Light or dark" \
  L-bars-white-raw.png "White" L-bars-navy-raw.png "Navy"
rm -rf $bin
