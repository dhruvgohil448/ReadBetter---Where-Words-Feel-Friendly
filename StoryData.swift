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
                    imageName: "story_the_happy_cat_0"
                ),
                StoryPage(
                    text: "Luna loves to play in the sun. She likes to chase butterflies in the garden.",
                    highlightedWords: ["play", "sun", "chase", "garden"],
                    imageName: "story_the_happy_cat_1"
                ),
                StoryPage(
                    text: "When Luna is tired, she takes a nap on her favorite pillow. She dreams of fish and birds.",
                    highlightedWords: ["tired", "nap", "pillow", "dreams", "fish", "birds"],
                    imageName: "story_the_happy_cat_2"
                ),
                StoryPage(
                    text: "Luna is the best cat. She makes everyone smile. The end!",
                    highlightedWords: ["best", "cat", "smile"],
                    imageName: "story_the_happy_cat_3"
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
                    imageName: "story_a_day_at_the_beach_0"
                ),
                StoryPage(
                    text: "Sam builds a big sand castle. He uses a bucket and a shovel.",
                    highlightedWords: ["builds", "sand", "castle", "bucket", "shovel"],
                    imageName: "story_a_day_at_the_beach_1"
                ),
                StoryPage(
                    text: "The waves are cool and fun. Sam jumps in the water and splashes around.",
                    highlightedWords: ["waves", "cool", "water", "jumps", "splashes"],
                    imageName: "story_a_day_at_the_beach_2"
                ),
                StoryPage(
                    text: "At the end of the day, Sam eats ice cream. What a wonderful day!",
                    highlightedWords: ["end", "day", "eats", "ice", "cream", "wonderful"],
                    imageName: "story_a_day_at_the_beach_3"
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
                    imageName: "story_the_magical_garden_0"
                ),
                StoryPage(
                    text: "One day, a curious girl named Emma found the hidden gate. She pushed it open carefully.",
                    highlightedWords: ["curious", "hidden", "gate", "pushed", "carefully"],
                    imageName: "story_the_magical_garden_1"
                ),
                StoryPage(
                    text: "Inside the garden, beautiful flowers bloomed everywhere. Butterflies danced in the warm sunshine.",
                    highlightedWords: ["beautiful", "flowers", "bloomed", "butterflies", "danced", "sunshine"],
                    imageName: "story_the_magical_garden_2"
                ),
                StoryPage(
                    text: "Emma discovered that the garden was magical. The flowers could sing and the trees could whisper stories.",
                    highlightedWords: ["discovered", "magical", "flowers", "whisper", "stories"],
                    imageName: "story_the_magical_garden_3"
                ),
                StoryPage(
                    text: "Emma promised to take care of the garden. She visited every day and made many new friends.",
                    highlightedWords: ["promised", "garden", "visited", "friends"],
                    imageName: "story_the_magical_garden_4"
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
                    imageName: "story_the_brave_little_robot_0"
                ),
                StoryPage(
                    text: "One night, the power went out! All the machines stopped working. The factory was dark and quiet.",
                    highlightedWords: ["night", "power", "machines", "stopped", "working", "factory", "quiet"],
                    imageName: "story_the_brave_little_robot_1"
                ),
                StoryPage(
                    text: "Beep was scared, but he knew he had to be brave. He used his tiny flashlight to find the problem.",
                    highlightedWords: ["scared", "brave", "flashlight", "problem"],
                    imageName: "story_the_brave_little_robot_2"
                ),
                StoryPage(
                    text: "After searching everywhere, Beep found a broken wire. He fixed it carefully with his special tools.",
                    highlightedWords: ["searching", "everywhere", "broken", "fixed", "carefully", "special"],
                    imageName: "story_the_brave_little_robot_3"
                ),
                StoryPage(
                    text: "The lights came back on! All the other robots cheered for Beep. He was a hero!",
                    highlightedWords: ["lights", "robots", "cheered", "hero"],
                    imageName: "story_the_brave_little_robot_4"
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
                    imageName: "story_the_mystery_of_rainbow_mountain_0"
                ),
                StoryPage(
                    text: "She assembled a team of brave explorers for the expedition. They prepared their equipment carefully, knowing the journey would be challenging and unpredictable.",
                    highlightedWords: ["assembled", "explorers", "expedition", "equipment", "challenging", "unpredictable"],
                    imageName: "story_the_mystery_of_rainbow_mountain_1"
                ),
                StoryPage(
                    text: "As they climbed higher, the temperature dropped dramatically. The mountain seemed to change colors with every passing hour, creating a spectacular display.",
                    highlightedWords: ["climbed", "temperature", "dramatically", "mountain", "spectacular", "display"],
                    imageName: "story_the_mystery_of_rainbow_mountain_2"
                ),
                StoryPage(
                    text: "After three days of difficult climbing, they finally reached the summit. What they discovered there was absolutely extraordinary.",
                    highlightedWords: ["difficult", "climbing", "finally", "summit", "discovered", "absolutely", "extraordinary"],
                    imageName: "story_the_mystery_of_rainbow_mountain_3"
                ),
                StoryPage(
                    text: "The treasure was not gold or jewels. It was a magnificent view of the entire world below, painted in every color of the rainbow. The real treasure was the adventure itself!",
                    highlightedWords: ["treasure", "magnificent", "entire", "painted", "rainbow", "adventure"],
                    imageName: "story_the_mystery_of_rainbow_mountain_4"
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
                    imageName: "story_the_inventors_dream_0"
                ),
                StoryPage(
                    text: "Her first one hundred experiments failed miserably. But Maya refused to give up. She believed that determination was more important than immediate success.",
                    highlightedWords: ["experiments", "miserably", "refused", "determination", "important", "immediate", "success"],
                    imageName: "story_the_inventors_dream_1"
                ),
                StoryPage(
                    text: "One rainy afternoon, Maya accidentally discovered something incredible. By combining unexpected ingredients, she created a material that could translate any language instantly.",
                    highlightedWords: ["accidentally", "discovered", "incredible", "combining", "unexpected", "ingredients", "translate", "instantly"],
                    imageName: "story_the_inventors_dream_2"
                ),
                StoryPage(
                    text: "Her invention revolutionized the way people around the world understood each other. Different cultures could finally share their stories and traditions without any barriers.",
                    highlightedWords: ["invention", "revolutionized", "understood", "cultures", "traditions", "barriers"],
                    imageName: "story_the_inventors_dream_3"
                ),
                StoryPage(
                    text: "Maya received many prestigious awards for her contribution to humanity. But what made her happiest was seeing children from different countries becoming friends.",
                    highlightedWords: ["prestigious", "awards", "contribution", "humanity", "happiest", "countries", "becoming"],
                    imageName: "story_the_inventors_dream_4"
                )
            ],
            difficulty: .hard,
            practiceWords: ["extraordinary", "communicate", "laboratory", "determination", "accidentally", "incredible", "revolutionized", "prestigious", "contribution"]
        ),
        
        // MARK: - New Easy Stories
        Story(
            title: "The Friendly Dragon",
            subtitle: "A dragon learns about making friends",
            icon: "flame.fill",
            content: [
                StoryPage(
                    text: "Spark was a little dragon with shiny blue scales. He lived alone in a cozy cave on top of a big hill.",
                    highlightedWords: ["dragon", "shiny", "blue", "scales", "cave", "hill"],
                    imageName: "story_the_friendly_dragon_0"
                ),
                StoryPage(
                    text: "Spark wanted to make friends, but everyone was scared of him. When he smiled, fire came out!",
                    highlightedWords: ["friends", "scared", "smiled", "fire"],
                    imageName: "story_the_friendly_dragon_1"
                ),
                StoryPage(
                    text: "One cold night, some lost birds needed help. Spark used his warm fire to keep them safe and cozy.",
                    highlightedWords: ["cold", "night", "birds", "help", "warm", "safe", "cozy"],
                    imageName: "story_the_friendly_dragon_2"
                ),
                StoryPage(
                    text: "The birds told everyone how kind Spark was. Soon, many animals came to visit the friendly dragon!",
                    highlightedWords: ["told", "kind", "soon", "animals", "visit", "friendly"],
                    imageName: "story_the_friendly_dragon_3"
                ),
                StoryPage(
                    text: "Now Spark has lots of friends. He learned that being kind is the best way to make friends. The end!",
                    highlightedWords: ["friends", "learned", "kind", "best", "way"],
                    imageName: "story_the_friendly_dragon_4"
                )
            ],
            difficulty: .easy,
            practiceWords: ["dragon", "shiny", "scales", "friends", "scared", "warm", "safe", "kind", "friendly", "learned"]
        ),
        
        Story(
            title: "The Little Train",
            subtitle: "A story about never giving up",
            icon: "train.side.front.car",
            content: [
                StoryPage(
                    text: "Toby was a small blue train. He worked at the train yard pulling heavy loads every day.",
                    highlightedWords: ["small", "blue", "train", "worked", "heavy", "loads"],
                    imageName: "story_the_little_train_0"
                ),
                StoryPage(
                    text: "One day, a very big hill blocked the track. The big trains said it was too hard to climb.",
                    highlightedWords: ["big", "hill", "blocked", "track", "hard", "climb"],
                    imageName: "story_the_little_train_1"
                ),
                StoryPage(
                    text: "But the children on the other side needed their toys! Toby decided to try his very best.",
                    highlightedWords: ["children", "side", "needed", "toys", "decided", "best"],
                    imageName: "story_the_little_train_2"
                ),
                StoryPage(
                    text: "I think I can, I think I can! Toby said as he climbed higher and higher up the steep hill.",
                    highlightedWords: ["think", "climbed", "higher", "steep"],
                    imageName: "story_the_little_train_3"
                ),
                StoryPage(
                    text: "Toby made it to the top! The children cheered with joy. Toby learned he could do anything if he tried!",
                    highlightedWords: ["made", "top", "cheered", "joy", "anything", "tried"],
                    imageName: "story_the_little_train_4"
                )
            ],
            difficulty: .easy,
            practiceWords: ["train", "small", "heavy", "climb", "children", "decided", "higher", "steep", "cheered", "tried"]
        ),
        
        Story(
            title: "Sunny the Sharing Fish",
            subtitle: "Learning to share with others",
            icon: "fish.fill",
            content: [
                StoryPage(
                    text: "Sunny was a beautiful fish with bright golden scales. She swam in the deep blue ocean.",
                    highlightedWords: ["beautiful", "fish", "bright", "golden", "scales", "ocean"],
                    imageName: "story_sunny_the_sharing_fish_0"
                ),
                StoryPage(
                    text: "All the other fish wanted to play with Sunny. But Sunny only wanted to swim alone.",
                    highlightedWords: ["other", "fish", "wanted", "play", "swim", "alone"],
                    imageName: "story_sunny_the_sharing_fish_1"
                ),
                StoryPage(
                    text: "One day, Sunny got caught in a net! She was very scared and called for help.",
                    highlightedWords: ["caught", "net", "scared", "called", "help"],
                    imageName: "story_sunny_the_sharing_fish_2"
                ),
                StoryPage(
                    text: "All the fish worked together to free Sunny. They pulled and pulled until she was safe!",
                    highlightedWords: ["worked", "together", "free", "pulled", "safe"],
                    imageName: "story_sunny_the_sharing_fish_3"
                ),
                StoryPage(
                    text: "Sunny was so happy! She shared her favorite treats with everyone. Now she loves playing with friends!",
                    highlightedWords: ["happy", "shared", "favorite", "treats", "everyone", "playing", "friends"],
                    imageName: "story_sunny_the_sharing_fish_4"
                )
            ],
            difficulty: .easy,
            practiceWords: ["beautiful", "golden", "scales", "ocean", "alone", "scared", "together", "shared", "friends", "playing"]
        ),
        
        // MARK: - New Medium Stories
        Story(
            title: "The Lost Puppy",
            subtitle: "An adventure to find home",
            icon: "pawprint.fill",
            content: [
                StoryPage(
                    text: "Biscuit was a fluffy brown puppy who loved to explore. One sunny morning, he wandered too far from home.",
                    highlightedWords: ["fluffy", "brown", "puppy", "explore", "sunny", "morning", "wandered"],
                    imageName: "story_the_lost_puppy_0"
                ),
                StoryPage(
                    text: "Biscuit looked around and felt worried. Everything looked strange and unfamiliar. Where was his family?",
                    highlightedWords: ["looked", "worried", "strange", "unfamiliar", "family"],
                    imageName: "story_the_lost_puppy_1"
                ),
                StoryPage(
                    text: "A wise old owl saw Biscuit crying. Follow the river, she hooted. It will lead you back to the village.",
                    highlightedWords: ["wise", "owl", "crying", "follow", "river", "hooted", "village"],
                    imageName: "story_the_lost_puppy_2"
                ),
                StoryPage(
                    text: "Along the way, Biscuit met a friendly rabbit who walked with him. Together they were not so scared.",
                    highlightedWords: ["along", "friendly", "rabbit", "walked", "together", "scared"],
                    imageName: "story_the_lost_puppy_3"
                ),
                StoryPage(
                    text: "Finally, Biscuit saw his red house! His family hugged him tight. He promised to never wander too far again.",
                    highlightedWords: ["finally", "house", "family", "hugged", "tight", "promised", "wander"],
                    imageName: "story_the_lost_puppy_4"
                )
            ],
            difficulty: .medium,
            practiceWords: ["fluffy", "explore", "wandered", "worried", "unfamiliar", "village", "friendly", "together", "promised", "finally"]
        ),
        
        Story(
            title: "Space Adventure",
            subtitle: "Exploring the amazing solar system",
            icon: "sparkles",
            content: [
                StoryPage(
                    text: "Captain Lily climbed into her shiny rocket ship. Today she would visit all the planets in our solar system!",
                    highlightedWords: ["captain", "climbed", "shiny", "rocket", "planets", "solar", "system"],
                    imageName: "story_space_adventure_0"
                ),
                StoryPage(
                    text: "First stop was Mercury, the smallest planet. It was very hot during the day and freezing cold at night!",
                    highlightedWords: ["mercury", "smallest", "planet", "hot", "freezing", "cold", "night"],
                    imageName: "story_space_adventure_1"
                ),
                StoryPage(
                    text: "Next came Jupiter, the giant planet with swirling storms. Captain Lily counted its many colorful moons.",
                    highlightedWords: ["jupiter", "giant", "swirling", "storms", "counted", "colorful", "moons"],
                    imageName: "story_space_adventure_2"
                ),
                StoryPage(
                    text: "Saturn was her favorite! Its beautiful rings sparkled like diamonds floating in space.",
                    highlightedWords: ["saturn", "favorite", "beautiful", "rings", "sparkled", "diamonds", "floating", "space"],
                    imageName: "story_space_adventure_3"
                ),
                StoryPage(
                    text: "After visiting Neptune, Captain Lily flew back to Earth. She dreamed of her next amazing space adventure!",
                    highlightedWords: ["neptune", "flew", "earth", "dreamed", "amazing", "adventure"],
                    imageName: "story_space_adventure_4"
                )
            ],
            difficulty: .medium,
            practiceWords: ["captain", "rocket", "planets", "solar", "mercury", "jupiter", "saturn", "neptune", "beautiful", "adventure"]
        ),
        
        Story(
            title: "The Kindness Tree",
            subtitle: "How helping others grows happiness",
            icon: "tree.fill",
            content: [
                StoryPage(
                    text: "In the middle of Sunshine Village stood a magical tree. Whenever someone did something kind, a new flower bloomed on its branches.",
                    highlightedWords: ["middle", "village", "magical", "tree", "kind", "flower", "bloomed", "branches"],
                    imageName: "story_the_kindness_tree_0"
                ),
                StoryPage(
                    text: "Young Mia noticed the tree looked sad with few flowers. She decided to spread kindness throughout the village.",
                    highlightedWords: ["noticed", "sad", "flowers", "decided", "spread", "kindness", "throughout"],
                    imageName: "story_the_kindness_tree_1"
                ),
                StoryPage(
                    text: "Mia helped Mrs. Chen carry her groceries. She shared her lunch with a hungry bird. She read stories to the younger children.",
                    highlightedWords: ["helped", "carry", "groceries", "shared", "lunch", "hungry", "stories", "younger"],
                    imageName: "story_the_kindness_tree_2"
                ),
                StoryPage(
                    text: "Other villagers saw what Mia was doing. They started being kind too! The baker gave free bread. The doctor helped for free.",
                    highlightedWords: ["villagers", "doing", "started", "baker", "gave", "free", "bread", "doctor"],
                    imageName: "story_the_kindness_tree_3"
                ),
                StoryPage(
                    text: "Soon the kindness tree was covered in thousands of beautiful flowers! Mia smiled knowing kindness spreads when we share it.",
                    highlightedWords: ["soon", "covered", "thousands", "beautiful", "smiled", "knowing", "spreads", "share"],
                    imageName: "story_the_kindness_tree_4"
                )
            ],
            difficulty: .medium,
            practiceWords: ["magical", "village", "bloomed", "branches", "kindness", "throughout", "groceries", "villagers", "thousands", "spreads"]
        ),
        
        // MARK: - New Hard Stories
        Story(
            title: "The Time-Traveling Book",
            subtitle: "An adventure through history",
            icon: "book.closed.fill",
            content: [
                StoryPage(
                    text: "Oliver discovered an ancient leather-bound book in his grandmother's dusty attic. Its golden pages shimmered mysteriously in the dim light.",
                    highlightedWords: ["discovered", "ancient", "leather", "grandmother's", "dusty", "attic", "golden", "shimmered", "mysteriously"],
                    imageName: "story_the_time_traveling_book_0"
                ),
                StoryPage(
                    text: "When Oliver opened the book and read aloud, the room began spinning wildly! Suddenly he found himself standing in ancient Egypt, surrounded by magnificent pyramids.",
                    highlightedWords: ["opened", "aloud", "spinning", "wildly", "suddenly", "ancient", "egypt", "surrounded", "magnificent", "pyramids"],
                    imageName: "story_the_time_traveling_book_1"
                ),
                StoryPage(
                    text: "Each chapter transported him to different historical periods. He witnessed the construction of medieval castles and sailed with brave explorers across uncharted oceans.",
                    highlightedWords: ["chapter", "transported", "historical", "periods", "witnessed", "construction", "medieval", "castles", "explorers", "uncharted"],
                    imageName: "story_the_time_traveling_book_2"
                ),
                StoryPage(
                    text: "Oliver met remarkable individuals throughout history who taught him valuable lessons. Scientists showed him the importance of curiosity. Artists demonstrated the power of creativity.",
                    highlightedWords: ["remarkable", "individuals", "throughout", "valuable", "lessons", "scientists", "importance", "curiosity", "demonstrated", "creativity"],
                    imageName: "story_the_time_traveling_book_3"
                ),
                StoryPage(
                    text: "Finally returning home, Oliver understood that history is not merely about memorizing dates. It is about understanding the extraordinary people who shaped our wonderful world.",
                    highlightedWords: ["returning", "understood", "history", "merely", "memorizing", "understanding", "extraordinary", "shaped", "wonderful"],
                    imageName: "story_the_time_traveling_book_4"
                )
            ],
            difficulty: .hard,
            practiceWords: ["discovered", "ancient", "mysteriously", "magnificent", "pyramids", "historical", "medieval", "remarkable", "curiosity", "extraordinary"]
        ),
        
        Story(
            title: "Ocean Explorers",
            subtitle: "Discovering the deep sea mysteries",
            icon: "water.waves",
            content: [
                StoryPage(
                    text: "Dr. Marina Chen commanded the research submarine Neptune as it descended into the mysterious depths of the Pacific Ocean. Her team was searching for undiscovered species.",
                    highlightedWords: ["commanded", "research", "submarine", "descended", "mysterious", "depths", "pacific", "ocean", "searching", "undiscovered", "species"],
                    imageName: "story_ocean_explorers_0"
                ),
                StoryPage(
                    text: "At two thousand meters below the surface, bioluminescent creatures illuminated the darkness. Jellyfish glowed like floating lanterns, creating an underwater light show.",
                    highlightedWords: ["thousand", "meters", "surface", "bioluminescent", "creatures", "illuminated", "darkness", "jellyfish", "glowed", "lanterns", "underwater"],
                    imageName: "story_ocean_explorers_1"
                ),
                StoryPage(
                    text: "The submarine discovered an enormous underwater cave system. Inside, they found prehistoric fish that scientists believed were extinct millions of years ago!",
                    highlightedWords: ["submarine", "discovered", "enormous", "underwater", "cave", "system", "prehistoric", "scientists", "believed", "extinct", "millions"],
                    imageName: "story_ocean_explorers_2"
                ),
                StoryPage(
                    text: "Dr. Chen carefully documented everything with specialized cameras. She collected water samples that might contain microorganisms completely unknown to science.",
                    highlightedWords: ["carefully", "documented", "specialized", "cameras", "collected", "samples", "microorganisms", "completely", "unknown", "science"],
                    imageName: "story_ocean_explorers_3"
                ),
                StoryPage(
                    text: "Returning to the surface, Dr. Chen knew their discoveries would revolutionize marine biology. The ocean still held countless secrets waiting to be explored by future generations.",
                    highlightedWords: ["returning", "surface", "discoveries", "revolutionize", "marine", "biology", "countless", "secrets", "explored", "generations"],
                    imageName: "story_ocean_explorers_4"
                )
            ],
            difficulty: .hard,
            practiceWords: ["submarine", "descended", "mysterious", "bioluminescent", "illuminated", "prehistoric", "extinct", "documented", "specialized", "revolutionize"]
        )
    ]
    
    // MARK: - Helper Functions
    static func stories(for difficulty: Word.Difficulty) -> [Story] {
        stories.filter { $0.difficulty == difficulty }
    }
    
    static var easyStories: [Story] {
        stories(for: .easy)
    }
    
    static var mediumStories: [Story] {
        stories(for: .medium)
    }
    
    static var hardStories: [Story] {
        stories(for: .hard)
    }
}
