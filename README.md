ReadBetter

Where words feel friendly — one syllable at a time

ReadBetter is an iOS app designed to help learners with dyslexia read with confidence. It combines dyslexia-friendly typography, syllable-based practice, and speech recognition to make reading feel calmer, clearer, and more supportive.

---

🌱 The Problem

For many people with dyslexia, reading can feel overwhelming. Letters may blur together, words can be hard to pronounce, and traditional reading apps often move too fast or offer little guidance.

ReadBetter was built with one simple belief:

Reading should feel kind, not stressful.

---

💙 What ReadBetter Does

ReadBetter supports dyslexic learners by breaking reading into small, manageable steps and giving gentle feedback along the way.

✨ Key Features

📖 Dyslexia-Friendly Reading
- OpenDyslexic font option for clearer letter shapes
- Tap any word to split it into syllables
- Slow (tortoise) pronunciation mode for careful listening
- Calm, low-distraction UI with themed backgrounds

🎤 Word Practice
- Choose difficulty: Easy, Medium, or Hard
- Short "take a deep breath" moment before each session
- Speech recognition to practice saying words aloud
- Phonetic + Levenshtein-style matching for supportive feedback
- Multiple attempts per word, points and badges for motivation

📷 Scan & Learn
- Scan real books or pages with the camera (Vision + Document Camera)
- Words are extracted and listed; tap to hear or practice any word
- Practice scanned words in the same flow as Word Practice

📊 Progress & Motivation
- Daily reading streaks (with bonus at 5+ days)
- Points and achievement badges (first word, first scan, words read, streaks, perfect pronunciations)
- Progress screen: stats, streak, and badge grid

🎨 Theming
- Four themes: Candy Land, Rainbow World, Jungle Safari, Space Explorer
- Theme picker on Home; decorations and colors adapt per theme

♿ Accessibility
- VoiceOver support and accessibility labels/hints
- Reduce Motion respected for animations
- Dyslexia font toggle (OpenDyslexic) app-wide
- Layout scales for iPhone and iPad (including landscape)

---

📁 Project Structure

```
Readbetter.swiftpm/
├── App/
│   ├── MyApp.swift           App entry, appearance
│   └── ContentView.swift     Root: onboarding vs main, navigation
├── Views/
│   ├── HomeView.swift        Home: greeting, Word of the Day, Practice, Scan, stats, tips
│   ├── OnboardingView.swift  First-run onboarding
│   ├── WordReadingView.swift  Word practice: difficulty, breath, syllables, mic, feedback
│   ├── DeepBreathView.swift  Pre-practice breathing screen
│   ├── ScannerView.swift     Scan pages, word list, practice from scan
│   └── ProgressView.swift    Stats, streak, badges
├── Models/
│   ├── Models.swift          Word, Badge, UserProgress, ReadingSession, etc.
│   └── WordData.swift        Word lists by difficulty, random words, word of the day
├── Services/
│   ├── SpeechService.swift           Text-to-speech (AVSpeechSynthesizer)
│   ├── SpeechRecognitionService.swift Mic + speech recognition
│   ├── PhoneticMatcher.swift          Pronunciation matching (Levenshtein + phonetic)
│   └── SyllableService.swift         Syllabification + Word creation
├── Components/
│   └── Components.swift     Buttons, cards, chips, badges, progress ring, etc.
├── Theme/
│   ├── Theme.swift          AppTheme (colors, typography, spacing, haptics)
│   └── ThemeManager.swift   Theme switching, DyslexiaManager, ThemedBackground
├── Utilities/
│   └── Accessibility.swift Accessibility helpers, modifiers, labels
├── Assets.xcassets/
├── Resources/               Fonts (e.g. OpenDyslexic)
├── AppInfo.plist
└── Package.swift
```

---

🧠 Technology & Design

- Swift 6 with strict concurrency
- SwiftUI for UI; adaptive layout for iPhone and iPad
- Speech framework for recognition and pronunciation practice
- AVFoundation for TTS and audio session
- Vision (VNRecognizeTextRequest, VNDocumentCameraViewController) for scanning and text extraction
- OpenDyslexic font (when dyslexia mode is on)
- Swift Package with .iOSApplication (iOS 16+); build and run from Xcode

---

📱 Requirements

- iOS 16.0 or later
- Xcode (latest recommended)
- Physical device recommended for speech recognition and document scanning

---

🚀 Getting Started

1. Clone the repository.
2. Open Readbetter.swiftpm in Xcode.
3. Select your team under Signing & Capabilities if needed.
4. Choose a simulator or a physical device.
5. Build and run (⌘R).

Speech recognition and document scanning work best on a real device.

---

🌈 Why ReadBetter Exists

ReadBetter started from a simple question:

What if reading apps were designed around how dyslexic minds actually work?

Instead of emphasizing speed or perfection, ReadBetter focuses on clarity, patience, and encouragement — helping learners build confidence at their own pace, one word at a time.

---

📄 License

MIT License
