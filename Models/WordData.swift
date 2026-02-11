import Foundation

// MARK: - Word Data
struct WordData {
    
    // MARK: - Easy Words (1-2 syllables, common)
    static let easyWords: [Word] = [
        Word(text: "apple", syllables: ["ap", "ple"], difficulty: .easy),
        Word(text: "book", syllables: ["book"], difficulty: .easy),
        Word(text: "cat", syllables: ["cat"], difficulty: .easy),
        Word(text: "dog", syllables: ["dog"], difficulty: .easy),
        Word(text: "fish", syllables: ["fish"], difficulty: .easy),
        Word(text: "happy", syllables: ["hap", "py"], difficulty: .easy),
        Word(text: "jump", syllables: ["jump"], difficulty: .easy),
        Word(text: "kind", syllables: ["kind"], difficulty: .easy),
        Word(text: "love", syllables: ["love"], difficulty: .easy),
        Word(text: "moon", syllables: ["moon"], difficulty: .easy),
        Word(text: "nest", syllables: ["nest"], difficulty: .easy),
        Word(text: "open", syllables: ["o", "pen"], difficulty: .easy),
        Word(text: "play", syllables: ["play"], difficulty: .easy),
        Word(text: "rain", syllables: ["rain"], difficulty: .easy),
        Word(text: "sun", syllables: ["sun"], difficulty: .easy),
        Word(text: "tree", syllables: ["tree"], difficulty: .easy),
        Word(text: "water", syllables: ["wa", "ter"], difficulty: .easy),
        Word(text: "yellow", syllables: ["yel", "low"], difficulty: .easy),
        Word(text: "zebra", syllables: ["ze", "bra"], difficulty: .easy),
        Word(text: "ball", syllables: ["ball"], difficulty: .easy),
        Word(text: "bird", syllables: ["bird"], difficulty: .easy),
        Word(text: "cake", syllables: ["cake"], difficulty: .easy),
        Word(text: "door", syllables: ["door"], difficulty: .easy),
        Word(text: "egg", syllables: ["egg"], difficulty: .easy),
        Word(text: "frog", syllables: ["frog"], difficulty: .easy),
        Word(text: "green", syllables: ["green"], difficulty: .easy),
        Word(text: "house", syllables: ["house"], difficulty: .easy),
        Word(text: "ice", syllables: ["ice"], difficulty: .easy),
        Word(text: "jam", syllables: ["jam"], difficulty: .easy),
        Word(text: "kite", syllables: ["kite"], difficulty: .easy),
    ]
    
    // MARK: - Medium Words (2-3 syllables)
    static let mediumWords: [Word] = [
        Word(text: "banana", syllables: ["ba", "na", "na"], difficulty: .medium),
        Word(text: "butterfly", syllables: ["but", "ter", "fly"], difficulty: .medium),
        Word(text: "chocolate", syllables: ["choc", "o", "late"], difficulty: .medium),
        Word(text: "dinosaur", syllables: ["di", "no", "saur"], difficulty: .medium),
        Word(text: "elephant", syllables: ["el", "e", "phant"], difficulty: .medium),
        Word(text: "family", syllables: ["fam", "i", "ly"], difficulty: .medium),
        Word(text: "garden", syllables: ["gar", "den"], difficulty: .medium),
        Word(text: "hospital", syllables: ["hos", "pi", "tal"], difficulty: .medium),
        Word(text: "important", syllables: ["im", "por", "tant"], difficulty: .medium),
        Word(text: "jellyfish", syllables: ["jel", "ly", "fish"], difficulty: .medium),
        Word(text: "kangaroo", syllables: ["kan", "ga", "roo"], difficulty: .medium),
        Word(text: "library", syllables: ["li", "brar", "y"], difficulty: .medium),
        Word(text: "mountain", syllables: ["moun", "tain"], difficulty: .medium),
        Word(text: "number", syllables: ["num", "ber"], difficulty: .medium),
        Word(text: "octopus", syllables: ["oc", "to", "pus"], difficulty: .medium),
        Word(text: "penguin", syllables: ["pen", "guin"], difficulty: .medium),
        Word(text: "question", syllables: ["ques", "tion"], difficulty: .medium),
        Word(text: "rainbow", syllables: ["rain", "bow"], difficulty: .medium),
        Word(text: "sandwich", syllables: ["sand", "wich"], difficulty: .medium),
        Word(text: "teacher", syllables: ["teach", "er"], difficulty: .medium),
        Word(text: "umbrella", syllables: ["um", "brel", "la"], difficulty: .medium),
        Word(text: "vegetable", syllables: ["veg", "e", "ta", "ble"], difficulty: .medium),
        Word(text: "wonderful", syllables: ["won", "der", "ful"], difficulty: .medium),
        Word(text: "adventure", syllables: ["ad", "ven", "ture"], difficulty: .medium),
        Word(text: "beautiful", syllables: ["beau", "ti", "ful"], difficulty: .medium),
    ]
    
    // MARK: - Hard Words (3+ syllables, less common)
    static let hardWords: [Word] = [
        Word(text: "absolutely", syllables: ["ab", "so", "lute", "ly"], difficulty: .hard),
        Word(text: "appreciate", syllables: ["ap", "pre", "ci", "ate"], difficulty: .hard),
        Word(text: "communicate", syllables: ["com", "mu", "ni", "cate"], difficulty: .hard),
        Word(text: "determination", syllables: ["de", "ter", "mi", "na", "tion"], difficulty: .hard),
        Word(text: "extraordinary", syllables: ["ex", "traor", "di", "nar", "y"], difficulty: .hard),
        Word(text: "imagination", syllables: ["i", "mag", "i", "na", "tion"], difficulty: .hard),
        Word(text: "investigate", syllables: ["in", "ves", "ti", "gate"], difficulty: .hard),
        Word(text: "mysterious", syllables: ["mys", "te", "ri", "ous"], difficulty: .hard),
        Word(text: "opportunity", syllables: ["op", "por", "tu", "ni", "ty"], difficulty: .hard),
        Word(text: "responsibility", syllables: ["re", "spon", "si", "bil", "i", "ty"], difficulty: .hard),
        Word(text: "temperature", syllables: ["tem", "per", "a", "ture"], difficulty: .hard),
        Word(text: "understand", syllables: ["un", "der", "stand"], difficulty: .hard),
        Word(text: "vocabulary", syllables: ["vo", "cab", "u", "lar", "y"], difficulty: .hard),
        Word(text: "hippopotamus", syllables: ["hip", "po", "pot", "a", "mus"], difficulty: .hard),
        Word(text: "encyclopedia", syllables: ["en", "cy", "clo", "pe", "di", "a"], difficulty: .hard),
    ]
    
    // MARK: - All Words
    private static let allWordsCache = easyWords + mediumWords + hardWords
    static var allWords: [Word] { allWordsCache }
    
    // MARK: - Helper Functions
    static func words(for difficulty: Word.Difficulty) -> [Word] {
        switch difficulty {
        case .easy:
            return easyWords
        case .medium:
            return mediumWords
        case .hard:
            return hardWords
        }
    }
    
    static func randomWord(difficulty: Word.Difficulty? = nil) -> Word {
        if let difficulty = difficulty {
            return words(for: difficulty).randomElement() ?? easyWords[0]
        }
        return allWords.randomElement() ?? easyWords[0]
    }
    
    static func randomWords(count: Int, difficulty: Word.Difficulty? = nil) -> [Word] {
        let sourceWords: [Word]
        if let difficulty = difficulty {
            sourceWords = words(for: difficulty)
        } else {
            sourceWords = allWords
        }
        return Array(sourceWords.shuffled().prefix(count))
    }
    
    // MARK: - Word of the Day
    static var wordOfTheDay: Word {
        let calendar = Calendar.current
        let dayOfYear = calendar.ordinality(of: .day, in: .year, for: Date()) ?? 1
        let index = dayOfYear % allWords.count
        return allWords[index]
    }
}
