import SwiftUI

// MARK: - Word Model
struct Word: Identifiable, Codable, Equatable {
    let id: UUID
    let text: String
    let syllables: [String]
    let phonetic: String
    let difficulty: Difficulty
    
    enum Difficulty: String, Codable, CaseIterable {
        case easy
        case medium
        case hard
        
        var displayName: String {
            rawValue.capitalized
        }
    }
    
    init(id: UUID = UUID(), text: String, syllables: [String], phonetic: String = "", difficulty: Difficulty = .easy) {
        self.id = id
        self.text = text
        self.syllables = syllables
        self.phonetic = phonetic.isEmpty ? text.lowercased() : phonetic
        self.difficulty = difficulty
    }
    
    var syllableCount: Int {
        syllables.count
    }
}

// MARK: - Story Model
struct Story: Identifiable, Codable {
    let id: UUID
    let title: String
    let subtitle: String
    let icon: String
    let content: [StoryPage]
    let difficulty: Word.Difficulty
    let practiceWords: [String]
    
    init(id: UUID = UUID(), title: String, subtitle: String, icon: String, content: [StoryPage], difficulty: Word.Difficulty, practiceWords: [String]) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.content = content
        self.difficulty = difficulty
        self.practiceWords = practiceWords
    }
    
    var pageCount: Int {
        content.count
    }
}

struct StoryPage: Identifiable, Codable {
    let id: UUID
    let text: String
    let highlightedWords: [String]
    let imageName: String?
    
    init(id: UUID = UUID(), text: String, highlightedWords: [String] = [], imageName: String? = nil) {
        self.id = id
        self.text = text
        self.highlightedWords = highlightedWords
        self.imageName = imageName
    }
}

// MARK: - Badge Model
struct Badge: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let description: String
    let icon: String
    let requirement: Requirement
    var isUnlocked: Bool
    var unlockedDate: Date?
    
    enum Requirement: Codable, Equatable {
        case wordsRead(count: Int)
        case streak(days: Int)
        case points(total: Int)
        case storiesCompleted(count: Int)
        case perfectPronunciation(count: Int)
        case firstWord
        case firstStory
        case firstScan
        
        var description: String {
            switch self {
            case .wordsRead(let count):
                return "Read \(count) words"
            case .streak(let days):
                return "Maintain a \(days)-day streak"
            case .points(let total):
                return "Earn \(total) points"
            case .storiesCompleted(let count):
                return "Complete \(count) stories"
            case .perfectPronunciation(let count):
                return "Get \(count) perfect pronunciations"
            case .firstWord:
                return "Read your first word"
            case .firstStory:
                return "Complete your first story"
            case .firstScan:
                return "Scan your first page"
            }
        }
    }
    
    static let allBadges: [Badge] = [
        Badge(id: "first_word", name: "First Steps", description: "You read your first word!", icon: "star.fill", requirement: .firstWord, isUnlocked: false),
        Badge(id: "first_story", name: "Story Time", description: "You completed your first story!", icon: "book.fill", requirement: .firstStory, isUnlocked: false),
        Badge(id: "first_scan", name: "Explorer", description: "You scanned your first page!", icon: "camera.fill", requirement: .firstScan, isUnlocked: false),
        Badge(id: "words_10", name: "Word Collector", description: "You've read 10 words!", icon: "text.word.spacing", requirement: .wordsRead(count: 10), isUnlocked: false),
        Badge(id: "words_50", name: "Word Master", description: "You've read 50 words!", icon: "textformat.abc", requirement: .wordsRead(count: 50), isUnlocked: false),
        Badge(id: "words_100", name: "Word Champion", description: "You've read 100 words!", icon: "trophy.fill", requirement: .wordsRead(count: 100), isUnlocked: false),
        Badge(id: "streak_3", name: "Consistent Reader", description: "3-day reading streak!", icon: "flame.fill", requirement: .streak(days: 3), isUnlocked: false),
        Badge(id: "streak_7", name: "Week Warrior", description: "7-day reading streak!", icon: "flame.circle.fill", requirement: .streak(days: 7), isUnlocked: false),
        Badge(id: "points_100", name: "Rising Star", description: "You've earned 100 points!", icon: "star.circle.fill", requirement: .points(total: 100), isUnlocked: false),
        Badge(id: "points_500", name: "Superstar", description: "You've earned 500 points!", icon: "sparkles", requirement: .points(total: 500), isUnlocked: false),
        Badge(id: "stories_3", name: "Story Explorer", description: "You've completed 3 stories!", icon: "books.vertical.fill", requirement: .storiesCompleted(count: 3), isUnlocked: false),
        Badge(id: "perfect_5", name: "Perfect Voice", description: "5 perfect pronunciations!", icon: "mic.badge.plus", requirement: .perfectPronunciation(count: 5), isUnlocked: false),
        Badge(id: "perfect_20", name: "Pronunciation Pro", description: "20 perfect pronunciations!", icon: "waveform.badge.plus", requirement: .perfectPronunciation(count: 20), isUnlocked: false),
    ]
}

// MARK: - User Progress Model
@MainActor
class UserProgress: ObservableObject {
    static let shared = UserProgress()
    
    @AppStorage("totalPoints") var totalPoints: Int = 0
    @AppStorage("currentStreak") var currentStreak: Int = 0
    @AppStorage("wordsRead") var wordsRead: Int = 0
    @AppStorage("storiesCompleted") var storiesCompleted: Int = 0
    @AppStorage("perfectPronunciations") var perfectPronunciations: Int = 0
    @AppStorage("scansCompleted") var scansCompleted: Int = 0
    @AppStorage("lastReadDate") var lastReadDateString: String = ""
    @AppStorage("unlockedBadgeIds") var unlockedBadgeIdsString: String = ""
    
    @Published var showingBadgeUnlock: Badge? = nil
    @Published var showingPointsAnimation: Int = 0
    
    private init() {
        checkAndUpdateStreak()
    }
    
    // MARK: - Badge Management
    var unlockedBadgeIds: Set<String> {
        get {
            Set(unlockedBadgeIdsString.split(separator: ",").map(String.init))
        }
        set {
            unlockedBadgeIdsString = newValue.joined(separator: ",")
        }
    }
    
    var badges: [Badge] {
        Badge.allBadges.map { badge in
            var mutableBadge = badge
            mutableBadge.isUnlocked = unlockedBadgeIds.contains(badge.id)
            return mutableBadge
        }
    }
    
    var unlockedBadges: [Badge] {
        badges.filter { $0.isUnlocked }
    }
    
    // MARK: - Streak Management
    var lastReadDate: Date? {
        get {
            guard !lastReadDateString.isEmpty else { return nil }
            return ISO8601DateFormatter().date(from: lastReadDateString)
        }
        set {
            if let date = newValue {
                lastReadDateString = ISO8601DateFormatter().string(from: date)
            } else {
                lastReadDateString = ""
            }
        }
    }
    
    func checkAndUpdateStreak() {
        guard let lastDate = lastReadDate else { return }
        
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let lastDay = calendar.startOfDay(for: lastDate)
        
        let daysDifference = calendar.dateComponents([.day], from: lastDay, to: today).day ?? 0
        
        if daysDifference > 1 {
            // Streak broken
            currentStreak = 0
        }
    }
    
    func recordActivity() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        if let lastDate = lastReadDate {
            let lastDay = calendar.startOfDay(for: lastDate)
            let daysDifference = calendar.dateComponents([.day], from: lastDay, to: today).day ?? 0
            
            if daysDifference == 1 {
                // Consecutive day
                currentStreak += 1
            } else if daysDifference > 1 {
                // Streak broken, start fresh
                currentStreak = 1
            }
            // Same day - don't change streak
        } else {
            // First activity
            currentStreak = 1
        }
        
        lastReadDate = Date()
        checkBadges()
    }
    
    // MARK: - Points
    func addPoints(_ points: Int, firstTry: Bool = false) {
        var earnedPoints = points
        
        // First try bonus
        if firstTry {
            earnedPoints += 5
        }
        
        // Streak multiplier
        if currentStreak >= 5 {
            earnedPoints = Int(Double(earnedPoints) * 1.5)
        }
        
        totalPoints += earnedPoints
        showingPointsAnimation = earnedPoints
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            self.showingPointsAnimation = 0
        }
        
        checkBadges()
    }
    
    // MARK: - Word Tracking
    func recordWordRead(perfectPronunciation: Bool = false) {
        wordsRead += 1
        recordActivity()
        
        if perfectPronunciation {
            perfectPronunciations += 1
        }
        
        checkBadges()
    }
    
    func recordStoryCompleted() {
        storiesCompleted += 1
        checkBadges()
    }
    
    func recordScanCompleted() {
        scansCompleted += 1
        checkBadges()
    }
    
    // MARK: - Badge Checking
    private func checkBadges() {
        for badge in Badge.allBadges {
            if unlockedBadgeIds.contains(badge.id) {
                continue
            }
            
            var shouldUnlock = false
            
            switch badge.requirement {
            case .firstWord:
                shouldUnlock = wordsRead >= 1
            case .firstStory:
                shouldUnlock = storiesCompleted >= 1
            case .firstScan:
                shouldUnlock = scansCompleted >= 1
            case .wordsRead(let count):
                shouldUnlock = wordsRead >= count
            case .streak(let days):
                shouldUnlock = currentStreak >= days
            case .points(let total):
                shouldUnlock = totalPoints >= total
            case .storiesCompleted(let count):
                shouldUnlock = storiesCompleted >= count
            case .perfectPronunciation(let count):
                shouldUnlock = perfectPronunciations >= count
            }
            
            if shouldUnlock {
                unlockBadge(badge)
            }
        }
    }
    
    private func unlockBadge(_ badge: Badge) {
        var ids = unlockedBadgeIds
        ids.insert(badge.id)
        unlockedBadgeIds = ids
        
        var unlockedBadge = badge
        unlockedBadge.isUnlocked = true
        unlockedBadge.unlockedDate = Date()
        
        DispatchQueue.main.async {
            self.showingBadgeUnlock = unlockedBadge
        }
    }
    
    // MARK: - Reset (for testing)
    func resetProgress() {
        totalPoints = 0
        currentStreak = 0
        wordsRead = 0
        storiesCompleted = 0
        perfectPronunciations = 0
        scansCompleted = 0
        lastReadDateString = ""
        unlockedBadgeIdsString = ""
    }
}

// MARK: - Practice Result
struct PracticeResult {
    let word: Word
    let attempts: Int
    let wasSuccessful: Bool
    let wasFirstTry: Bool
    let pointsEarned: Int
    
    var feedbackMessage: String {
        if wasFirstTry {
            return "Perfect! First try!"
        } else if wasSuccessful {
            return "Great job! You did it!"
        } else {
            return "Nice effort! Keep practicing!"
        }
    }
}

// MARK: - Reading Session
class ReadingSession: ObservableObject {
    @Published var currentWord: Word?
    @Published var wordsCompleted: [Word] = []
    @Published var currentAttempts: Int = 0
    @Published var sessionPoints: Int = 0
    @Published var isShowingResult: Bool = false
    @Published var lastResult: PracticeResult?
    
    let maxAttempts = 3
    
    func startWord(_ word: Word) {
        currentWord = word
        currentAttempts = 0
        isShowingResult = false
        lastResult = nil
    }
    
    func recordAttempt(successful: Bool) -> PracticeResult? {
        guard let currentWord = currentWord else { return nil }
        currentAttempts += 1
        
        if successful || currentAttempts >= maxAttempts {
            let wasFirstTry = successful && currentAttempts == 1
            let points = successful ? 10 : 5
            
            let result = PracticeResult(
                word: currentWord,
                attempts: currentAttempts,
                wasSuccessful: successful,
                wasFirstTry: wasFirstTry,
                pointsEarned: points
            )
            
            if successful {
                wordsCompleted.append(currentWord)
            }
            sessionPoints += points
            lastResult = result
            isShowingResult = true
            
            return result
        }
        
        return nil
    }
    
    func nextWord(from words: [Word]) {
        let remainingWords = words.filter { word in
            !wordsCompleted.contains(where: { $0.id == word.id })
        }
        
        if let nextWord = remainingWords.first {
            startWord(nextWord)
        } else {
            currentWord = nil
        }
    }
    
    func reset() {
        currentWord = nil
        wordsCompleted = []
        currentAttempts = 0
        sessionPoints = 0
        isShowingResult = false
        lastResult = nil
    }
}
