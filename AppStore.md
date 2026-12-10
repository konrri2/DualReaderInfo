# DualReader – App Store Connect fields

Everything App Store Connect asks for, ready to paste. This file is excluded from the GitHub Pages site (`_config.yml`).

## App information

| Field | Value |
|---|---|
| Name (max 30) | DualReader |
| Subtitle (max 30) | Two languages, side by side |
| Bundle ID | `pl.edu.leszczynski.dualReader.DualReader` |
| SKU | `dualreader-ios` |
| Primary language | English (U.S.) |
| Primary category | Books |
| Secondary category | Education |
| Version | 1.0 |
| Copyright | 2026 Konrad Leszczyński |
| Price | Free |
| Devices | iPhone, iPad (iOS 18.3 or later) |

## URLs


| Field | Required | URL |
|---|---|---|
| Privacy Policy URL | Yes | `https://konrri2.github.io/DualReaderInfo/Privacy` |
| Support URL | Yes | `https://konrri2.github.io/DualReaderInfo/Support` |
| Marketing URL | No | `https://konrri2.github.io/DualReaderInfo/Marketing` |
| License agreement | No | Apple's standard EULA (terms in `TermsAndConditions.md` link to it) |

## Promotional text (max 170)

Read a translation with the original beside it. Find your place in either book with one tap, listen with on-device voices, or speed-read one word at a time.

## Description (max 4000)

DualReader puts the same book in two languages next to each other, so you can read a translation with the original beside it and find your place in either one.

• Two books side by side, or one above the other on iPhone. Drag the divider to give one book the whole screen.
• Find your place in the other book: one tap brings the second book to the same scene, even when the two editions split their chapters differently.
• Read aloud with the voices on your device, in any language they speak, or download a natural-sounding model voice (Kokoro or PocketTTS) that runs entirely on your iPhone or iPad. The sentence being read is highlighted, and reading carries on with the screen locked. Play and pause from the Lock Screen.
• RSVP speed reading: one word at a time, from 30 to 600 words a minute, with the word marked in the book beside it.
• Tap any word to read aloud or start RSVP from there, bookmark it, translate the passage, or find it in the other book.
• Translate passages on your device with Apple's offline translation.
• Search both books at once, ignoring accents. Or jump to any percentage of a book.
• Bookmarks that mark their words in the page.
• Continuous scrolling or one chapter at a time. Four reading themes (white, black, sand, navy), fonts including OpenDyslexic, and any text size.
• Remembers where you left every book.
• Made for iPhone and iPad, in either orientation.

Opens EPUB files without DRM.

No account. No ads. No tracking.

## Keywords (max 100, comma-separated, no spaces)

```
bilingual,parallel,translation,epub,ebook,language,learning,rsvp,speed,text to speech,tts,dyslexia
```

(98 characters. Don't repeat words from the name or subtitle; Apple already indexes those.)

## What's New (version 1.0)

First release.

## Screenshots (required)

Use public-domain books (e.g. an English and a Polish edition of the same public-domain novel), not the copyrighted test books.

| Display | Size (portrait) | Needed because |
|---|---|---|
| iPhone 6.9" | 1320 × 2868 | Required for iPhone |
| iPad 13" | 2064 × 2752 | Required, the app supports iPad |

Suggested shots (3–10 per device):
1. Two books stacked (iPhone) / side by side (iPad).
2. Voice reading with its sentence highlighted.
3. RSVP with the word marked in the book.
4. The tap action bar on a word.
5. Search results across both books.
6. Reading themes / OpenDyslexic.

App Preview video is optional.

## App Privacy (nutrition label)

- **Data collection:** "No, we do not collect data from this app."
- Result on the store: **Data Not Collected**.
- Basis: books, places, bookmarks and settings stay on the device; no analytics or ad SDKs. The only network use is downloading model voices from Hugging Face and translation languages through iOS, neither of which sends user data.

## Age rating

Answer **None / No** to every content question; no unrestricted web access, no user-generated content, no messaging, no gambling, no ads. Expected rating: **4+**.

## Export compliance

The app uses only HTTPS through Apple's networking (model downloads), which is exempt.
- Question "Does your app use encryption?" → **No** (only exempt, standard encryption).
- To skip the question on every upload, add to the target's Info:
  `ITSAppUsesNonExemptEncryption` = `NO`

## Content rights

"Does your app contain, show, or access third-party content?" → **No** (the app ships no books; users open their own files). Bundled/downloaded third-party assets are openly licensed:
- Kokoro-82M (Apache 2.0), PocketTTS by Kyutai (CC BY 4.0), FluidAudio (Apache 2.0), OpenDyslexic (SIL OFL).

## App Review information

- Sign-in required: **No**
- Contact: first name, last name, phone, email (fill in App Store Connect; not published)
- Notes for the reviewer:

> DualReader opens EPUB files without DRM. To test, open two EPUB files with "Choose EPUB File…" in each pane (any public-domain EPUB from Project Gutenberg works, e.g. the same title in two languages). Read aloud: tap the speaker, choose "System" voice (no download). Kokoro/PocketTTS voices download several hundred MB from huggingface.co on first use. Background audio mode is used only to keep reading aloud with the screen locked.

Consider attaching a sample EPUB pair as an App Review attachment.

## Before submitting – checklist

- [ ] Publish this folder as a GitHub repo with Pages enabled, and check the three URLs open.
- [ ] Add `PrivacyInfo.xcprivacy` to the app target. The app uses `UserDefaults`/`@AppStorage`, a required-reason API: declare `NSPrivacyAccessedAPICategoryUserDefaults` with reason `CA92.1`, `NSPrivacyTracking` = false, no collected data types. Also check FluidAudio ships its own privacy manifest.
- [ ] Add `ITSAppUsesNonExemptEncryption` = `NO` (see above).
- [x] App icon: `dualreader-icon.png` is 1024×1024 with no alpha channel.
- [ ] Test on the oldest supported iOS (app target is 18.3; the project-level default is 26.4).
- [ ] Make screenshots for iPhone 6.9" and iPad 13".
- [ ] Archive in Xcode → upload → TestFlight check on a real device → submit for review.
