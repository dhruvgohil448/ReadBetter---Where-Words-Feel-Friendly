import Foundation

// MARK: - Phonetic Matcher
final class PhoneticMatcher: @unchecked Sendable {
    static let shared = PhoneticMatcher()
    
    // Similarity threshold for accepting pronunciation (70%)
    let acceptanceThreshold: Double = 0.70
    
    // Higher threshold for "perfect" pronunciation (90%)
    let perfectThreshold: Double = 0.90
    
    private init() {}
    
    // MARK: - Main Comparison Method
    func compare(spoken: String, expected: String) -> MatchResult {
        let normalizedSpoken = normalize(spoken)
        let normalizedExpected = normalize(expected)
        
        // Calculate various similarity metrics
        let levenshteinSimilarity = calculateLevenshteinSimilarity(normalizedSpoken, normalizedExpected)
        let phoneticSimilarity = calculatePhoneticSimilarity(normalizedSpoken, normalizedExpected)
        
        // Weight the metrics (Levenshtein: 60%, Phonetic: 40%)
        let combinedSimilarity = (levenshteinSimilarity * 0.6) + (phoneticSimilarity * 0.4)
        
        let isAccepted = combinedSimilarity >= acceptanceThreshold
        let isPerfect = combinedSimilarity >= perfectThreshold
        
        return MatchResult(
            spoken: spoken,
            expected: expected,
            similarity: combinedSimilarity,
            isAccepted: isAccepted,
            isPerfect: isPerfect,
            feedback: generateFeedback(similarity: combinedSimilarity, isAccepted: isAccepted)
        )
    }
    
    // MARK: - Normalize Text
    private func normalize(_ text: String) -> String {
        return text
            .lowercased()
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "[^a-z]", with: "", options: .regularExpression)
    }
    
    // MARK: - Levenshtein Distance
    private func levenshteinDistance(_ s1: String, _ s2: String) -> Int {
        let s1Array = Array(s1)
        let s2Array = Array(s2)
        let m = s1Array.count
        let n = s2Array.count
        
        if m == 0 { return n }
        if n == 0 { return m }
        
        var matrix = [[Int]](repeating: [Int](repeating: 0, count: n + 1), count: m + 1)
        
        for i in 0...m {
            matrix[i][0] = i
        }
        for j in 0...n {
            matrix[0][j] = j
        }
        
        for i in 1...m {
            for j in 1...n {
                if s1Array[i - 1] == s2Array[j - 1] {
                    matrix[i][j] = matrix[i - 1][j - 1]
                } else {
                    matrix[i][j] = min(
                        matrix[i - 1][j] + 1,      // deletion
                        matrix[i][j - 1] + 1,      // insertion
                        matrix[i - 1][j - 1] + 1   // substitution
                    )
                }
            }
        }
        
        return matrix[m][n]
    }
    
    // MARK: - Levenshtein Similarity (0.0 to 1.0)
    private func calculateLevenshteinSimilarity(_ s1: String, _ s2: String) -> Double {
        let distance = levenshteinDistance(s1, s2)
        let maxLength = max(s1.count, s2.count)
        
        if maxLength == 0 {
            return 1.0
        }
        
        return 1.0 - (Double(distance) / Double(maxLength))
    }
    
    // MARK: - Phonetic Similarity
    private func calculatePhoneticSimilarity(_ s1: String, _ s2: String) -> Double {
        // Convert to phonetic representations
        let phonetic1 = toPhonetic(s1)
        let phonetic2 = toPhonetic(s2)
        
        return calculateLevenshteinSimilarity(phonetic1, phonetic2)
    }
    
    // MARK: - Simple Phonetic Encoding (Soundex-like)
    private func toPhonetic(_ text: String) -> String {
        let chars = Array(text.lowercased())
        guard !chars.isEmpty else { return "" }
        
        var result = String(chars[0])
        
        // Phonetic groupings (similar sounds get same code)
        let phonemeGroups: [Character: Character] = [
            "b": "1", "f": "1", "p": "1", "v": "1",
            "c": "2", "g": "2", "j": "2", "k": "2", "q": "2", "s": "2", "x": "2", "z": "2",
            "d": "3", "t": "3",
            "l": "4",
            "m": "5", "n": "5",
            "r": "6"
        ]
        
        var lastCode: Character? = nil
        
        for i in 1..<chars.count {
            let char = chars[i]
            
            // Skip vowels and certain consonants
            if let code = phonemeGroups[char] {
                if code != lastCode {
                    result.append(code)
                    lastCode = code
                }
            } else {
                lastCode = nil
            }
        }
        
        return result
    }
    
    // MARK: - Generate Feedback
    private func generateFeedback(similarity: Double, isAccepted: Bool) -> String {
        if similarity >= perfectThreshold {
            return "Perfect pronunciation!"
        } else if similarity >= 0.85 {
            return "Excellent! Almost perfect!"
        } else if similarity >= acceptanceThreshold {
            return "Great job! That's correct!"
        } else if similarity >= 0.50 {
            return "Getting closer! Try again."
        } else if similarity >= 0.30 {
            return "Keep practicing! Listen carefully."
        } else {
            return "Let's try that again. Listen to the word first."
        }
    }
    
    // MARK: - Similar Enough (Strict: exact match OR Levenshtein distance <= 1)
    /// Returns true if spoken word matches expected: exact match after normalization,
    /// or Levenshtein distance <= 1 (allows one character difference).
    /// Normalizes: lowercase, trim whitespace, remove punctuation.
    func similarEnough(spoken: String, expected: String) -> Bool {
        let normalizedSpoken = normalize(spoken)
        let normalizedExpected = normalize(expected)
        
        if normalizedSpoken == normalizedExpected {
            return true
        }
        return levenshteinDistance(normalizedSpoken, normalizedExpected) <= 1
    }
    
    // MARK: - Check if words sound alike
    func soundsLike(_ word1: String, _ word2: String) -> Bool {
        let result = compare(spoken: word1, expected: word2)
        return result.isAccepted
    }
    
    // MARK: - Get similarity percentage
    func similarityPercentage(_ spoken: String, _ expected: String) -> Int {
        let result = compare(spoken: spoken, expected: expected)
        return Int(result.similarity * 100)
    }
}

// MARK: - Match Result
struct MatchResult {
    let spoken: String
    let expected: String
    let similarity: Double
    let isAccepted: Bool
    let isPerfect: Bool
    let feedback: String
    
    var similarityPercentage: Int {
        return Int(similarity * 100)
    }
    
    var emoji: String {
        if isPerfect {
            return "🌟"
        } else if isAccepted {
            return "✅"
        } else if similarity >= 0.50 {
            return "💪"
        } else {
            return "🔄"
        }
    }
}

// MARK: - String Extension
extension String {
    func pronunciationMatches(_ expected: String, threshold: Double = 0.70) -> Bool {
        let result = PhoneticMatcher.shared.compare(spoken: self, expected: expected)
        return result.similarity >= threshold
    }
    
    func pronunciationSimilarity(to expected: String) -> Double {
        return PhoneticMatcher.shared.compare(spoken: self, expected: expected).similarity
    }
}
