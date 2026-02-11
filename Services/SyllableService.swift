import Foundation

// MARK: - Syllable Service
final class SyllableService: Sendable {
    static let shared = SyllableService()
    
    private let vowels: Set<Character> = ["a", "e", "i", "o", "u", "y"]
    private let consonants: Set<Character> = ["b", "c", "d", "f", "g", "h", "j", "k", "l", "m", "n", "p", "q", "r", "s", "t", "v", "w", "x", "z"]
    
    // Common consonant blends that shouldn't be split
    private let consonantBlends: Set<String> = [
        "bl", "br", "ch", "cl", "cr", "dr", "fl", "fr", "gl", "gr",
        "ph", "pl", "pr", "sc", "sh", "sk", "sl", "sm", "sn", "sp",
        "st", "str", "sw", "th", "tr", "tw", "wh", "wr", "sch", "scr",
        "shr", "spl", "spr", "squ", "thr"
    ]
    
    // Common word endings
    private let commonEndings: Set<String> = [
        "tion", "sion", "ness", "ment", "able", "ible", "ful", "less",
        "ly", "ing", "ed", "er", "est", "ous", "ive", "al", "ial"
    ]
    
    private init() {}
    
    // MARK: - Main Syllabification Method
    func syllabify(_ word: String) -> [String] {
        let lowercased = word.lowercased().trimmingCharacters(in: .whitespaces)
        
        guard lowercased.count > 0 else { return [] }
        guard lowercased.count > 2 else { return [lowercased] }
        
        // First check if we have a pre-defined syllabification
        if let predefined = getPredefinedSyllables(lowercased) {
            return predefined
        }
        
        // Use algorithmic syllabification
        return algorithmicSyllabify(lowercased)
    }
    
    // MARK: - Pre-defined Syllables
    private static let wordLookup: [String: [String]] = {
        Dictionary(uniqueKeysWithValues: WordData.allWords.map { ($0.text.lowercased(), $0.syllables) })
    }()
    
    private func getPredefinedSyllables(_ word: String) -> [String]? {
        Self.wordLookup[word]
    }
    
    // MARK: - Algorithmic Syllabification
    private func algorithmicSyllabify(_ word: String) -> [String] {
        var syllables: [String] = []
        var currentSyllable = ""
        let chars = Array(word)
        var i = 0
        
        while i < chars.count {
            let char = chars[i]
            currentSyllable.append(char)
            
            // Check if we should split here
            if i < chars.count - 1 {
                let nextChar = chars[i + 1]
                
                if shouldSplit(current: char, next: nextChar, position: i, word: chars, currentSyllable: currentSyllable) {
                    // Ensure syllable has at least one vowel before splitting
                    if hasVowel(currentSyllable) {
                        syllables.append(currentSyllable)
                        currentSyllable = ""
                    }
                }
            }
            
            i += 1
        }
        
        // Add the last syllable
        if !currentSyllable.isEmpty {
            // If last syllable has no vowel, merge with previous
            if !hasVowel(currentSyllable) && !syllables.isEmpty {
                syllables[syllables.count - 1] += currentSyllable
            } else {
                syllables.append(currentSyllable)
            }
        }
        
        // Post-process: handle silent e and short syllables
        syllables = postProcess(syllables)
        
        return syllables.isEmpty ? [word] : syllables
    }
    
    // MARK: - Split Decision
    private func shouldSplit(current: Character, next: Character, position: Int, word: [Character], currentSyllable: String) -> Bool {
        let isCurrentVowel = vowels.contains(current)
        let isNextVowel = vowels.contains(next)
        
        // Don't split if we're at the start
        guard position > 0 else { return false }
        
        // Don't split very short syllables
        guard currentSyllable.count >= 2 else { return false }
        
        // Rule 1: Split between two vowels (hi-atus pattern)
        // Exception: common diphthongs like "ea", "ou", "ai"
        if isCurrentVowel && isNextVowel {
            let vowelPair = String([current, next])
            let commonDiphthongs: Set<String> = ["ea", "ou", "ai", "ei", "oa", "oo", "ee", "ie", "au"]
            if !commonDiphthongs.contains(vowelPair) {
                return true
            }
        }
        
        // Rule 2: Split after vowel before single consonant (V/CV pattern)
        // Exception: Don't split if consonant is followed by 'le' or 'r' endings
        if isCurrentVowel && !isNextVowel {
            // Look ahead to see the pattern
            if position + 2 < word.count {
                let afterNext = word[position + 2]
                
                // Don't split if it's a consonant blend
                let possibleBlend = String([next, afterNext])
                if consonantBlends.contains(possibleBlend) {
                    return true // Split before the blend
                }
                
                // V-CV pattern: split after the vowel
                if vowels.contains(afterNext) {
                    return true
                }
            }
        }
        
        // Rule 3: Split between consonants (VC/CV pattern)
        if !isCurrentVowel && !isNextVowel && hasVowel(currentSyllable) {
            // Check if next consonants form a blend
            if position + 1 < word.count {
                let possibleBlend = String([current, next])
                if !consonantBlends.contains(possibleBlend) {
                    return true
                }
            }
        }
        
        return false
    }
    
    // MARK: - Helper Methods
    private func hasVowel(_ string: String) -> Bool {
        for char in string.lowercased() {
            if vowels.contains(char) {
                return true
            }
        }
        return false
    }
    
    private func postProcess(_ syllables: [String]) -> [String] {
        guard syllables.count > 1 else { return syllables }
        
        var result = syllables
        
        // Merge very short syllables (1 character without vowel)
        var i = 0
        while i < result.count {
            if result[i].count == 1 && !hasVowel(result[i]) {
                if i > 0 {
                    result[i - 1] += result[i]
                    result.remove(at: i)
                } else if i < result.count - 1 {
                    result[i + 1] = result[i] + result[i + 1]
                    result.remove(at: i)
                }
            } else {
                i += 1
            }
        }
        
        // Handle silent 'e' at the end
        if let lastSyllable = result.last, lastSyllable == "e" && result.count > 1 {
            result[result.count - 2] += result[result.count - 1]
            result.removeLast()
        }
        
        return result
    }
    
    // MARK: - Count Syllables
    func countSyllables(_ word: String) -> Int {
        return syllabify(word).count
    }
    
    // MARK: - Create Word Model
    func createWord(from text: String, difficulty: Word.Difficulty = .easy) -> Word {
        let cleanText = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !cleanText.isEmpty else {
            return Word(text: "word", syllables: ["word"], difficulty: .easy)
        }
        let syllables = syllabify(cleanText)
        return Word(text: cleanText, syllables: syllables.isEmpty ? [cleanText] : syllables, difficulty: difficulty)
    }
    
    // MARK: - Batch Processing
    func syllabifyMany(_ words: [String]) -> [[String]] {
        return words.map { syllabify($0) }
    }
}

// MARK: - String Extension for Syllables
extension String {
    var syllables: [String] {
        SyllableService.shared.syllabify(self)
    }
    
    var syllableCount: Int {
        SyllableService.shared.countSyllables(self)
    }
}
