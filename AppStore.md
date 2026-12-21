# Polyleaf – App Store Connect fields

Everything App Store Connect asks for, ready to paste. This file is excluded from the GitHub Pages site (`_config.yml`).

## App information

| Field | Value |
|---|---|
| Name (max 30) | Polyleaf |
| Subtitle (max 30) | Dual Reader · Local AI Voices |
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

Free AI voices that run on your iPhone: download once, keep forever. No account, no subscription, works offline. Read a book in two languages, side by side.

## Description (max 4000)

Read a book in two languages side by side, and listen to it with AI voices that run entirely on your iPhone or iPad. Free, with no account and no subscription.

FREE AI ON YOUR DEVICE
• Natural-sounding neural voices (the open-source Kokoro and PocketTTS models) run on your iPhone or iPad, not in the cloud.
• Download a voice once and it is yours. No account, no sign-in, no subscription, no monthly fee.
• Works offline: on a plane, in the mountains or underground, reading aloud and translation keep working.
• Your books never leave your device. Nothing is uploaded or analysed anywhere else.
• English, Spanish, French, German, Italian, Portuguese, Mandarin and Japanese, plus every voice your device already has, in any language it speaks.
• The sentence being read is highlighted, reading carries on with the screen locked, and you can play and pause from the Lock Screen.

TWO LANGUAGES, SIDE BY SIDE
• Two books side by side, or one above the other on iPhone. Drag the divider to give one book the whole screen.
• Find your place in the other book: one tap brings the second book to the same scene, even when the two editions split their chapters differently.
• RSVP speed reading: one word at a time, from 30 to 600 words a minute, with the word marked in the book beside it.
• Tap any word to read aloud or start RSVP from there, bookmark it, translate the passage, or find it in the other book.
• Translate passages on your device with Apple's offline translation.
• Search both books at once, ignoring accents. Or jump to any percentage of a book.
• Bookmarks that mark their words in the page.
• Continuous scrolling or one chapter at a time. Four reading themes (white, black, sand, navy), fonts including OpenDyslexic, and any text size.
• Remembers where you left every book.
• Made for iPhone and iPad, in either orientation.

Opens EPUB files without DRM.

Free. No account. No subscription. No ads. No tracking.

## Keywords (max 100, comma-separated, no spaces)

```
bilingual,parallel,translation,epub,ebook,language,learning,private,offline,tts,rsvp,speed,dyslexia
```

(99 characters. "dual", "reader", "local", "ai" and "voices" are in the subtitle, so they are left out here; "tts" covers text to speech. Don't repeat words from the name or subtitle; Apple already indexes those.)

## What's New (version 1.0)

First release.

## Screenshots (required)

Use public-domain books (e.g. an English and a Polish edition of the same public-domain novel), not the copyrighted test books.

| Display | Size (portrait) | Needed because |
|---|---|---|
| iPhone 6.9" | 1320 × 2868 | Required for iPhone |
| iPad 13" | 2064 × 2752 | Required, the app supports iPad |

Suggested shots (3–10 per device). The first two show in search results, so they carry the two main points; put a short caption on each:
1. Two books stacked (iPhone) / side by side (iPad). Caption: "Two languages, side by side".
2. AI voice reading with its sentence highlighted. Caption: "Free AI voices on your device. No account, no subscription".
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

> Polyleaf opens EPUB files without DRM. To test, open two EPUB files with "Choose EPUB File…" in each pane (any public-domain EPUB from Project Gutenberg works, e.g. the same title in two languages). Read aloud: tap the speaker, choose "System" voice (no download). Kokoro/PocketTTS voices download several hundred MB from huggingface.co on first use. Background audio mode is used only to keep reading aloud with the screen locked.

Consider attaching a sample EPUB pair as an App Review attachment.

## Before submitting – checklist

- [ ] Publish this folder as a GitHub repo with Pages enabled, and check the three URLs open.
- [ ] Add `PrivacyInfo.xcprivacy` to the app target. The app uses `UserDefaults`/`@AppStorage`, a required-reason API: declare `NSPrivacyAccessedAPICategoryUserDefaults` with reason `CA92.1`, `NSPrivacyTracking` = false, no collected data types. Also check FluidAudio ships its own privacy manifest.
- [ ] Add `ITSAppUsesNonExemptEncryption` = `NO` (see above).
- [x] App icon: `dualreader-icon.png` is 1024×1024 with no alpha channel.
- [ ] Test on the oldest supported iOS (app target is 18.3; the project-level default is 26.4).
- [ ] Make screenshots for iPhone 6.9" and iPad 13".
- [ ] Archive in Xcode → upload → TestFlight check on a real device → submit for review.
