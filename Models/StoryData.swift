import Foundation

// MARK: - Story Data
struct StoryData {
    
    static let stories: [Story] = [
        // MARK: - Easy Stories
        Story(
            title: "The Happy Cat",
            subtitle: "A simple story about a friendly cat",
            icon: "cat.fill",
            content: [
                StoryPage(
                    text: "Luna is a happy cat. She has soft fur and big green eyes.",
                    highlightedWords: ["happy", "cat", "soft", "green", "eyes"],
                    imageName: "HappyCat-1"
                ),
                StoryPage(
                    text: "Luna loves to play in the sun. She likes to chase butterflies in the garden.",
                    highlightedWords: ["play", "sun", "chase", "garden"],
                    imageName: "HappyCat-2"
                ),
                StoryPage(
                    text: "When Luna is tired, she takes a nap on her favorite pillow. She dreams of fish and birds.",
                    highlightedWords: ["tired", "nap", "pillow", "dreams", "fish", "birds"],
                    imageName: "HappyCat-3"
                ),
                StoryPage(
                    text: "Luna is the best cat. She makes everyone smile. The end!",
                    highlightedWords: ["best", "cat", "smile"],
                    imageName: "HappyCat-4"
                )
            ],
            difficulty: .easy,
            practiceWords: ["happy", "cat", "soft", "green", "play", "sun", "garden", "tired", "pillow", "fish"]
        ),
        
        Story(
            title: "A Day at the Beach",
            subtitle: "Fun in the sand and waves",
            icon: "beach.umbrella.fill",
            content: [
                StoryPage(
                    text: "Today is a sunny day. Sam and his family go to the beach.",
                    highlightedWords: ["sunny", "day", "family", "beach"],
                    imageName: "BeachStoryImage1"
                ),
                StoryPage(
                    text: "Sam builds a big sand castle. He uses a bucket and a shovel.",
                    highlightedWords: ["builds", "sand", "castle", "bucket", "shovel"],
                    imageName: "BeachStoryImage2"
                ),
                StoryPage(
                    text: "The waves are cool and fun. Sam jumps in the water and splashes around.",
                    highlightedWords: ["waves", "cool", "water", "jumps", "splashes"],
                    imageName: "BeachStoryImage3"
                ),
                StoryPage(
                    text: "At the end of the day, Sam eats ice cream. What a wonderful day!",
                    highlightedWords: ["end", "day", "eats", "ice", "cream", "wonderful"],
                    imageName: "BeachStoryImage4"
                )
            ],
            difficulty: .easy,
            practiceWords: ["sunny", "family", "beach", "castle", "bucket", "waves", "water", "wonderful"]
        ),
        
        // MARK: - Medium Stories
        Story(
            title: "The Magical Garden",
            subtitle: "Discover a secret world of flowers",
            icon: "leaf.fill",
            content: [
                StoryPage(
                    text: "Behind the old house, there was a secret garden. Nobody had visited it for many years.",
                    highlightedWords: ["behind", "secret", "garden", "visited", "years"],
                    imageName: "magicalImage1"
                ),
                StoryPage(
                    text: "One day, a curious girl named Emma found the hidden gate. She pushed it open carefully.",
                    highlightedWords: ["curious", "hidden", "gate", "pushed", "carefully"],
                    imageName: "magicalImage2"
                ),
                StoryPage(
                    text: "Inside the garden, beautiful flowers bloomed everywhere. Butterflies danced in the warm sunshine.",
                    highlightedWords: ["beautiful", "flowers", "bloomed", "butterflies", "danced", "sunshine"],
                    imageName: "magicalImage3"
                ),
                StoryPage(
                    text: "Emma discovered that the garden was magical. The flowers could sing and the trees could whisper stories.",
                    highlightedWords: ["discovered", "magical", "flowers", "whisper", "stories"],
                    imageName: "magicalImage4"
                ),
                StoryPage(
                    text: "Emma promised to take care of the garden. She visited every day and made many new friends.",
                    highlightedWords: ["promised", "garden", "visited", "friends"],
                    imageName: "magicalImage5"
                )
            ],
            difficulty: .medium,
            practiceWords: ["secret", "garden", "curious", "beautiful", "butterflies", "discovered", "magical", "promised"]
        ),
        
        Story(
            title: "The Brave Little Robot",
            subtitle: "An adventure of courage and friendship",
            icon: "cpu.fill",
            content: [
                StoryPage(
                    text: "Beep was a small robot who lived in a busy factory. He helped make toys for children around the world.",
                    highlightedWords: ["robot", "factory", "helped", "children", "world"],
                    imageName: "RobotImage1"
                ),
                StoryPage(
                    text: "One night, the power went out! All the machines stopped working. The factory was dark and quiet.",
                    highlightedWords: ["night", "power", "machines", "stopped", "working", "factory", "quiet"],
                    imageName: "RobotImage2"
                ),
                StoryPage(
                    text: "Beep was scared, but he knew he had to be brave. He used his tiny flashlight to find the problem.",
                    highlightedWords: ["scared", "brave", "flashlight", "problem"],
                    imageName: "RobotImage3"
                ),
                StoryPage(
                    text: "After searching everywhere, Beep found a broken wire. He fixed it carefully with his special tools.",
                    highlightedWords: ["searching", "everywhere", "broken", "fixed", "carefully", "special"],
                    imageName: "RobotImage4"
                ),
                StoryPage(
                    text: "The lights came back on! All the other robots cheered for Beep. He was a hero!",
                    highlightedWords: ["lights", "robots", "cheered", "hero"],
                    imageName: "RobotImage5"
                )
            ],
            difficulty: .medium,
            practiceWords: ["robot", "factory", "children", "machines", "working", "brave", "searching", "special", "hero"]
        ),
        
        // MARK: - Hard Stories
        Story(
            title: "The Mystery of Rainbow Mountain",
            subtitle: "An exciting adventure story",
            icon: "mountain.2.fill",
            content: [
                StoryPage(
                    text: "Professor Oakley had spent her entire life studying the mysterious Rainbow Mountain. Legend said that at its peak, you could find a treasure of unimaginable wonder.",
                    highlightedWords: ["professor", "mysterious", "mountain", "legend", "treasure", "unimaginable", "wonder"],
                    imageName: "RainbowImage 1"
                ),
                StoryPage(
                    text: "She assembled a team of brave explorers for the expedition. They prepared their equipment carefully, knowing the journey would be challenging and unpredictable.",
                    highlightedWords: ["assembled", "explorers", "expedition", "equipment", "challenging", "unpredictable"],
                    imageName: "RainbowImage 2"
                ),
                StoryPage(
                    text: "As they climbed higher, the temperature dropped dramatically. The mountain seemed to change colors with every passing hour, creating a spectacular display.",
                    highlightedWords: ["climbed", "temperature", "dramatically", "mountain", "spectacular", "display"],
                    imageName: "RainbowImage 3"
                ),
                StoryPage(
                    text: "After three days of difficult climbing, they finally reached the summit. What they discovered there was absolutely extraordinary.",
                    highlightedWords: ["difficult", "climbing", "finally", "summit", "discovered", "absolutely", "extraordinary"],
                    imageName: "RainbowImage 4"
                ),
                StoryPage(
                    text: "The treasure was not gold or jewels. It was a magnificent view of the entire world below, painted in every color of the rainbow. The real treasure was the adventure itself!",
                    highlightedWords: ["treasure", "magnificent", "entire", "painted", "rainbow", "adventure"],
                    imageName: "RainbowImage 5"
                )
            ],
            difficulty: .hard,
            practiceWords: ["mysterious", "treasure", "expedition", "equipment", "temperature", "spectacular", "extraordinary", "magnificent", "adventure"]
        ),
        
        Story(
            title: "The Inventor's Dream",
            subtitle: "A story about creativity and perseverance",
            icon: "lightbulb.fill",
            content: [
                StoryPage(
                    text: "Maya was an extraordinary young inventor who dreamed of creating something that would help people communicate better. She worked in her laboratory every day.",
                    highlightedWords: ["extraordinary", "inventor", "dreamed", "creating", "communicate", "laboratory"],
                    imageName: "InvestorStoryImage1"
                ),
                StoryPage(
                    text: "Her first one hundred experiments failed miserably. But Maya refused to give up. She believed that determination was more important than immediate success.",
                    highlightedWords: ["experiments", "miserably", "refused", "determination", "important", "immediate", "success"],
                    imageName: "InvestorStoryImage2"
                ),
                StoryPage(
                    text: "One rainy afternoon, Maya accidentally discovered something incredible. By combining unexpected ingredients, she created a material that could translate any language instantly.",
                    highlightedWords: ["accidentally", "discovered", "incredible", "combining", "unexpected", "ingredients", "translate", "instantly"],
                    imageName: "InvestorStoryImage3"
                ),
                StoryPage(
                    text: "Her invention revolutionized the way people around the world understood each other. Different cultures could finally share their stories and traditions without any barriers.",
                    highlightedWords: ["invention", "revolutionized", "understood", "cultures", "traditions", "barriers"],
                    imageName: "InvestorStoryImage4"
                ),
                StoryPage(
                    text: "Maya received many prestigious awards for her contribution to humanity. But what made her happiest was seeing children from different countries becoming friends.",
                    highlightedWords: ["prestigious", "awards", "contribution", "humanity", "happiest", "countries", "becoming"],
                    imageName: "InvestorStoryImage5"
                )
            ],
            difficulty: .hard,
            practiceWords: ["extraordinary", "communicate", "laboratory", "determination", "accidentally", "incredible", "revolutionized", "prestigious", "contribution"]
        )
    ]
    
    // MARK: - Helper Functions
    static let storiesPerLevel = 2
    
    private static let easyStoriesCache = stories.filter { $0.difficulty == .easy }
    private static let mediumStoriesCache = stories.filter { $0.difficulty == .medium }
    private static let hardStoriesCache = stories.filter { $0.difficulty == .hard }
    
    static func stories(for difficulty: Word.Difficulty) -> [Story] {
        switch difficulty {
        case .easy: return easyStoriesCache
        case .medium: return mediumStoriesCache
        case .hard: return hardStoriesCache
        }
    }
    
    /// Returns at most 2 stories per difficulty level
    static func storiesLimited(for difficulty: Word.Difficulty) -> [Story] {
        Array(stories(for: difficulty).prefix(storiesPerLevel))
    }
    
    static var easyStories: [Story] { easyStoriesCache }
    static var mediumStories: [Story] { mediumStoriesCache }
    static var hardStories: [Story] { hardStoriesCache }
}
