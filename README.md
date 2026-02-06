ReadBetter

Where words feel friendly — one syllable at a time

ReadBetter is an iOS app designed to help learners with dyslexia read with confidence.  
It combines dyslexia-friendly typography, syllable-based practice, and speech recognition to make reading feel calmer, clearer, and more supportive.

🌱 The Problem

For many people with dyslexia, reading can feel overwhelming.  
Letters may blur together, words can be hard to pronounce, and traditional reading apps often move too fast or offer little guidance.

ReadBetter was built with one simple belief:

💬 Reading should feel kind, not stressful.

💙 What ReadBetter Does

ReadBetter supports dyslexic learners by breaking reading into small, manageable steps and giving gentle feedback along the way.

✨ Key Features

📖 Dyslexia-Friendly Reading
- OpenDyslexic font for clearer letter shapes  
- Tap-to-split syllables to understand word structure  
- Slow pronunciation mode for careful listening  
- Calm, low-distraction UI designed for focus  

🎤 Pronunciation Practice
- Speech recognition to practice speaking words aloud  
- Phonetic and similarity matching using Levenshtein logic  
- Multiple attempts without pressure  
- Instant, supportive feedback  

📚 Interactive Stories
- Short, friendly stories with tap-to-practice words  
- Easy, medium, and hard reading levels  
- Highlighted vocabulary for focused learning  

📷 Document Scanner
- Scan real books or worksheets using the camera  
- Detect words directly from a page  
- Practice anywhere — home, school, or library  

📊 Progress and Motivation
- Daily streaks and points to encourage consistency  
- Achievement badges for milestones  
- Simple progress tracking over time  

♿ Accessibility
- Full VoiceOver support  
- Dynamic Type for adjustable text size  
- Reduce Motion support  
- Clear accessibility labels and hints  

🎨 Theming and Comfort
- Light and dark modes  
- Customizable colors for visual comfort  

📁 Project Structure

```
Readbetter.swiftpm/
├── App/                    # App entry & root view
│   ├── MyApp.swift
│   └── ContentView.swift
├── Views/                  # All screen views
│   ├── HomeView.swift
│   ├── OnboardingView.swift
│   ├── WordReadingView.swift
│   ├── StoryViews.swift
│   ├── ScannerView.swift
│   ├── ProgressView.swift
│   └── SettingsView.swift
├── Models/                 # Data models & content
│   ├── Models.swift
│   ├── StoryData.swift
│   └── WordData.swift
├── Services/               # Business logic & APIs
│   ├── SpeechService.swift
│   ├── SpeechRecognitionService.swift
│   ├── PhoneticMatcher.swift
│   └── SyllableService.swift
├── Components/             # Reusable UI components
│   └── Components.swift
├── Theme/                  # Theming & appearance
│   ├── Theme.swift
│   └── ThemeManager.swift
├── Utilities/              # Helpers & extensions
│   └── Accessibility.swift
├── Assets.xcassets/        # Images & colors
├── Resources/              # Fonts (OpenDyslexic)
└── AppInfo.plist
```

🧠 Technology and Design

ReadBetter is built using modern Apple technologies with a strong focus on safety, performance, and accessibility.

- Swift 6 with strict concurrency  
- SwiftUI for a clean, adaptive interface  
- Speech framework for pronunciation practice  
- AVFoundation for text-to-speech and audio handling  
- Vision for document scanning and text detection  
- OpenDyslexic font for dyslexia-friendly typography  

📱 Requirements
- iOS 16.0 or later  
- Xcode 15 or later  
- A physical device is recommended for speech recognition and camera features  

🚀 Getting Started
- Clone the repository  
- Open Readbetter.swiftpm in Xcode  
- Select a simulator or physical device  
- Build and run using Command + R  

ℹ️ Speech recognition and document scanning work best on a physical device.

🌈 Why I Built ReadBetter

ReadBetter started from a simple question:

What if reading apps were designed around how dyslexic minds actually work?

Instead of forcing speed or perfection, ReadBetter focuses on clarity, patience, and encouragement — helping learners build confidence at their own pace, one word at a time.

📄 License

MIT License

