#!/bin/zsh
# Renders the captioned iPhone screenshots from the *-raw.png captures at
# 1206 × 2622, the size App Store Connect takes for "iPhone with Dynamic
# Island (medium display)" (6.1"/6.3"). Run from anywhere.
set -e
cd "${0:A:h}/../iphone"
W=1206 H=2622
bin=$(mktemp -d)
for s in frame compose compare; do swiftc -O ../tools/$s.swift -o $bin/$s 2>/dev/null; done

$bin/frame 01-two-books-raw.png        01-two-books.png        "Two languages, side by side" $W $H
$bin/frame 02-tts-raw.png              02-ai-voice.png         "Free AI voices, right on your device" $W $H
$bin/frame 03-rsvp-raw.png             03-rsvp.png             "Speed-read word by word, in place" $W $H
$bin/frame 04-actions-raw.png          04-word-actions.png     "Tap a word to listen, translate or bookmark" $W $H
$bin/frame 05-search-raw.png           05-search.png           "Search both books at once" $W $H
$bin/frame 06-themes-raw.png           06-themes.png           "Reading themes for day and night" $W $H
$bin/frame 07-full-screen-raw.png      07-full-screen.png      "Hide the other book and just read" $W $H
$bin/frame 08-full-screen-dark-raw.png 08-full-screen-dark.png "Dark themes for reading at night" $W $H
$bin/compose 09-landscape.png $W $H "Turn your phone sideways" \
  09-landscape-a-raw.png "Both books side by side" 09-landscape-b-raw.png "Or one book, full screen"

# Comparisons: two looks or modes on one image.
$bin/compare 10-theme-split.png $W $H split "Pick the colours you like" \
  10-theme-a-raw.png "Sand" 10-theme-b-raw.png "Navy"
$bin/compare 11-listen-or-read.png $W $H pair "Listen or speed-read" \
  02-tts-raw.png "AI voice" 03-rsvp-raw.png "Word by word"
$bin/compare 12-dyslexia-font.png $W $H pair "A font made for dyslexia" \
  12-font-a-raw.png "System" 12-font-b-raw.png "OpenDyslexic"

# Bars hidden: scrolling hides the toolbar and both book headers.
$bin/frame 13-scrolled-navy-raw.png    13-scrolled-navy.png    "Scroll, and the controls step aside" $W $H
$bin/frame 13-scrolled-black-raw.png   14-scrolled-black.png   "Just the two books, nothing else" $W $H
$bin/compare 15-controls-hide.png $W $H pair "Controls only when you want them" \
  13-bars-sand-raw.png "Tap to show" 13-scrolled-sand-raw.png "Scroll to hide"
$bin/compare 16-light-dark-scrolled.png $W $H pair "Light or dark, no clutter" \
  13-scrolled-white-raw.png "White" 13-scrolled-black-raw.png "Black"
$bin/compare 17-white-navy.png $W $H pair "Four reading themes" \
  13-bars-white-raw.png "White" 13-scrolled-navy-raw.png "Navy"

# Landscape: two phones on one portrait image. L-*-raw.png are 2868 × 1320.
$bin/compose 18-landscape-listen-read.png $W $H "Sideways: listen or speed-read" \
  L-tts-raw.png "AI voice reads aloud" L-rsvp-raw.png "Or one word at a time"
$bin/compare 19-landscape-listen-read-tilted.png $W $H stagger "Sideways: listen or speed-read" \
  L-tts-raw.png "AI voice" L-rsvp-raw.png "Word by word"
$bin/compose 20-landscape-controls.png $W $H "More room when you turn it" \
  L-bars-black-raw.png "Controls on top" L-scrolled-black-raw.png "Scroll and they hide"
$bin/compare 21-landscape-dark.png $W $H stagger "Dark themes for night reading" \
  L-scrolled-navy-raw.png "Navy" L-scrolled-black-raw.png "Black"
$bin/compose 22-landscape-day-night.png $W $H "Day or night, sideways" \
  L-scrolled-white-raw.png "White" L-scrolled-navy-raw.png "Navy"
$bin/compare 23-landscape-actions.png $W $H stagger "Tap any word" \
  L-actions-white-raw.png "Listen, translate, bookmark" 23-scrolled-raw.png "Or just keep reading"
$bin/compose 24-landscape-sand-navy.png $W $H "Two books, one screen" \
  L-bars-sand-raw.png "Sand" L-bars-navy-raw.png "Navy"

# Portrait and landscape together.
$bin/compare 25-mixed-sand-navy.png $W $H mixed "Upright or sideways" \
  13-scrolled-sand-raw.png "Portrait" L-scrolled-navy-raw.png "Landscape"
$bin/compare 26-mixed-white-black.png $W $H mixed "Read it any way you hold it" \
  13-scrolled-white-raw.png "Portrait" L-scrolled-black-raw.png "Landscape"
$bin/compare 27-mixed-tts.png $W $H mixed "Listen in any orientation" \
  02-tts-raw.png "Portrait" L-tts-raw.png "Landscape"

# Menus: M-*-raw.png are portrait, L-menu-*-raw.png landscape.
$bin/frame M-chapters-raw.png          28-menu-chapters.png    "Jump to any chapter" $W $H
$bin/frame M-appearance-half-raw.png   29-menu-appearance.png  "Text size, fonts and themes" $W $H
$bin/frame M-voices-raw.png            30-menu-voices.png      "Voices in many languages" $W $H
$bin/frame M-library-navy-raw.png      31-menu-library.png     "Switch books in a tap" $W $H
$bin/compare 32-menus-appearance-chapters.png $W $H pair "Everything one tap away" \
  M-appearance-full-raw.png "Appearance" M-chapters-raw.png "Chapters"
$bin/compare 33-menus-library-voices.png $W $H pair "Pick a book, pick a voice" \
  M-library-navy-raw.png "Library" M-voices-raw.png "Voices"
$bin/compose 34-landscape-menus.png $W $H "Menus work sideways too" \
  L-menu-library-raw.png "A book for each side" L-menu-appearance-raw.png "Fonts and themes"
$bin/compare 35-mixed-voices.png $W $H mixed "Choose a voice, then listen" \
  M-voices-raw.png "Voices" L-tts-raw.png "Reading aloud"

# The menu of a tapped word, after its last row has brought the books level.
$bin/frame 36-sync-actions-raw.png     36-sync-actions.png     "Sync between panes with quick actions" $W $H
rm -rf $bin
