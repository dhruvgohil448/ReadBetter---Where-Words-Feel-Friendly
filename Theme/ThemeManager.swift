import SwiftUI
import Foundation

// MARK: - Theme Type
enum AppThemeType: String, CaseIterable, Identifiable {
    case candy = "Candy Land"
    case rainbow = "Rainbow World"
    case jungle = "Jungle Safari"
    case space = "Space Explorer"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .candy: return "heart.fill"
        case .rainbow: return "sparkles"
        case .jungle: return "pawprint.fill"
        case .space: return "moon.stars.fill"
        }
    }
    
    var description: String {
        switch self {
        case .candy: return "Sweet treats and colorful fun!"
        case .rainbow: return "Bright colors everywhere!"
        case .jungle: return "Wild animals and adventure!"
        case .space: return "Stars, planets, and cosmic adventure!"
        }
    }
}

// MARK: - Theme Colors
struct ThemeColors {
    let background: Color
    let backgroundGradient: [Color]
    let cardBackground: Color
    let secondaryBackground: Color
    let primary: Color
    let primaryDark: Color
    let accent: Color
    let accentLight: Color
    let syllableColors: [Color]
    let success: Color
    let successLight: Color
    let warning: Color
    let error: Color
    let errorLight: Color
    let textPrimary: Color
    let textSecondary: Color
    let textMuted: Color
    let streak: Color
    let gold: Color
    let silver: Color
    let bronze: Color
}

// MARK: - Theme Manager
@MainActor
final class ThemeManager: ObservableObject {
    static let shared = ThemeManager()
    
    @AppStorage("selectedTheme") private var selectedThemeRaw: String = AppThemeType.candy.rawValue
    
    @Published var currentTheme: AppThemeType = .candy {
        didSet {
            selectedThemeRaw = currentTheme.rawValue
        }
    }
    
    private init() {
        // Load saved theme
        if let theme = AppThemeType(rawValue: selectedThemeRaw) {
            currentTheme = theme
        }
    }
    
    // MARK: - Theme Colors
    var colors: ThemeColors {
        switch currentTheme {
        case .candy:
            return candyColors
        case .rainbow:
            return rainbowColors
        case .jungle:
            return jungleColors
        case .space:
            return spaceColors
        }
    }
    
    // MARK: - Candy Land Theme Colors (Bright & Sweet)
    private var candyColors: ThemeColors {
        ThemeColors(
            background: Color(hex: "FFF0F5"),  // Lavender blush
            backgroundGradient: [Color(hex: "FFB6C1"), Color(hex: "DDA0DD"), Color(hex: "87CEEB")],
            cardBackground: Color(hex: "FFFFFF"),
            secondaryBackground: Color(hex: "FFE4EC"),
            primary: Color(hex: "FF69B4"),      // Hot pink
            primaryDark: Color(hex: "FF1493"),  // Deep pink
            accent: Color(hex: "FFD700"),        // Gold
            accentLight: Color(hex: "FFFACD"),   // Lemon chiffon
            syllableColors: [
                Color(hex: "FF6B6B"),  // Bright red (strawberry)
                Color(hex: "4ECDC4"),  // Turquoise (mint)
                Color(hex: "FFE66D"),  // Bright yellow (lemon)
                Color(hex: "95E1D3"),  // Mint green
                Color(hex: "F38181"),  // Coral
                Color(hex: "AA96DA"),  // Lavender
            ],
            success: Color(hex: "7ED957"),  // Bright green
            successLight: Color(hex: "C5F9A8"),
            warning: Color(hex: "FFB347"),  // Orange
            error: Color(hex: "FF6B6B"),    // Red
            errorLight: Color(hex: "FFB3B3"),
            textPrimary: Color(hex: "5D3A6B"),  // Purple
            textSecondary: Color(hex: "8B5A8B"),
            textMuted: Color(hex: "C4A8C4"),
            streak: Color(hex: "FF6B35"),
            gold: Color(hex: "FFD700"),
            silver: Color(hex: "C0C0C0"),
            bronze: Color(hex: "CD7F32")
        )
    }
    
    // MARK: - Rainbow World Theme Colors (Vibrant & Cheerful)
    private var rainbowColors: ThemeColors {
        ThemeColors(
            background: Color(hex: "F0F8FF"),  // Alice blue
            backgroundGradient: [Color(hex: "FFE5E5"), Color(hex: "FFFDE7"), Color(hex: "E8F5E9"), Color(hex: "E3F2FD")],
            cardBackground: Color(hex: "FFFFFF"),
            secondaryBackground: Color(hex: "FFF9C4"),
            primary: Color(hex: "FF6F61"),      // Coral
            primaryDark: Color(hex: "E54B4B"),  // Darker coral
            accent: Color(hex: "00C9A7"),        // Teal
            accentLight: Color(hex: "B2FFED"),
            syllableColors: [
                Color(hex: "FF6B6B"),  // Red
                Color(hex: "FFA94D"),  // Orange
                Color(hex: "FFE66D"),  // Yellow
                Color(hex: "69DB7C"),  // Green
                Color(hex: "74C0FC"),  // Blue
                Color(hex: "DA77F2"),  // Purple
            ],
            success: Color(hex: "51CF66"),  // Green
            successLight: Color(hex: "B2F2BB"),
            warning: Color(hex: "FFC078"),  // Orange
            error: Color(hex: "FF6B6B"),    // Red
            errorLight: Color(hex: "FFC9C9"),
            textPrimary: Color(hex: "2D3436"),
            textSecondary: Color(hex: "636E72"),
            textMuted: Color(hex: "B2BEC3"),
            streak: Color(hex: "FF6B35"),
            gold: Color(hex: "FFD700"),
            silver: Color(hex: "C0C0C0"),
            bronze: Color(hex: "CD7F32")
        )
    }
    
    // MARK: - Jungle Safari Theme Colors (Wild & Adventurous)
    private var jungleColors: ThemeColors {
        ThemeColors(
            background: Color(hex: "F0FFF0"),  // Honeydew
            backgroundGradient: [Color(hex: "98FB98"), Color(hex: "90EE90"), Color(hex: "8FBC8F")],
            cardBackground: Color(hex: "FFFFFF"),
            secondaryBackground: Color(hex: "D4EDDA"),
            primary: Color(hex: "2E8B57"),      // Sea green
            primaryDark: Color(hex: "228B22"),  // Forest green
            accent: Color(hex: "FF8C00"),        // Dark orange
            accentLight: Color(hex: "FFDAB9"),   // Peach puff
            syllableColors: [
                Color(hex: "32CD32"),  // Lime green
                Color(hex: "FF8C00"),  // Dark orange
                Color(hex: "FFD700"),  // Gold
                Color(hex: "8B4513"),  // Saddle brown
                Color(hex: "FF6347"),  // Tomato
                Color(hex: "4169E1"),  // Royal blue
            ],
            success: Color(hex: "32CD32"),  // Lime green
            successLight: Color(hex: "90EE90"),
            warning: Color(hex: "FFA500"),  // Orange
            error: Color(hex: "FF6347"),    // Tomato
            errorLight: Color(hex: "FFA07A"),
            textPrimary: Color(hex: "2F4F4F"),  // Dark slate gray
            textSecondary: Color(hex: "556B2F"),  // Olive drab
            textMuted: Color(hex: "8FBC8F"),
            streak: Color(hex: "FF6B35"),
            gold: Color(hex: "FFD700"),
            silver: Color(hex: "C0C0C0"),
            bronze: Color(hex: "CD7F32")
        )
    }
    
    // MARK: - Space Explorer Theme Colors (Cosmic & Mysterious)
    private var spaceColors: ThemeColors {
        ThemeColors(
            background: Color(hex: "0A0E27"),       // Deep space
            backgroundGradient: [Color(hex: "0A0E27"), Color(hex: "1A1F3A"), Color(hex: "2D1B4E")],
            cardBackground: Color(hex: "1E2642"),
            secondaryBackground: Color(hex: "162044"),
            primary: Color(hex: "00D4FF"),          // Cyan (space suit glow)
            primaryDark: Color(hex: "00A8CC"),
            accent: Color(hex: "FFD700"),           // Gold (stars)
            accentLight: Color(hex: "FFF8E7"),
            syllableColors: [
                Color(hex: "00D4FF"),  // Cyan
                Color(hex: "FF6B9D"),  // Cosmic pink
                Color(hex: "FFD700"),  // Gold
                Color(hex: "9D4EDD"),  // Violet
                Color(hex: "38FF9A"),  // Martian green
                Color(hex: "00FFC8"),  // Teal
            ],
            success: Color(hex: "38FF9A"),
            successLight: Color(hex: "7AFFC4"),
            warning: Color(hex: "FFB347"),
            error: Color(hex: "FF6B6B"),
            errorLight: Color(hex: "FFB3B3"),
            textPrimary: Color(hex: "FFFFFF"),
            textSecondary: Color(hex: "B8C5D6"),
            textMuted: Color(hex: "6B7A8F"),
            streak: Color(hex: "FF6B35"),
            gold: Color(hex: "FFD700"),
            silver: Color(hex: "C0C0C0"),
            bronze: Color(hex: "CD7F32")
        )
    }
    
    // MARK: - Switch Theme
    func setTheme(_ theme: AppThemeType) {
        withAnimation(.easeInOut(duration: 0.3)) {
            currentTheme = theme
        }
    }
}

// MARK: - Environment Key
private struct ThemeManagerKey: @MainActor EnvironmentKey {
    @MainActor static let defaultValue = ThemeManager.shared
}

extension EnvironmentValues {
    @MainActor
    var themeManager: ThemeManager {
        get { self[ThemeManagerKey.self] }
        set { self[ThemeManagerKey.self] = newValue }
    }
}

// MARK: - Dyslexia Font Manager
@MainActor
final class DyslexiaManager: ObservableObject {
    static let shared = DyslexiaManager()
    
    /// OpenDyslexic font names (from opendyslexic.regular.otf and opendyslexic.bold.otf)
    static let openDyslexicRegular = "OpenDyslexic-Regular"
    static let openDyslexicBold = "OpenDyslexic-Bold"
    
    @AppStorage("useDyslexiaFont") private var useDyslexiaFontStored: Bool = false
    
    @Published var isEnabled: Bool = false {
        didSet {
            useDyslexiaFontStored = isEnabled
        }
    }
    
    private init() {
        // Load saved preference
        isEnabled = useDyslexiaFontStored
    }
    
    // MARK: - Toggle Dyslexia Mode
    func toggle() {
        withAnimation(.easeInOut(duration: 0.3)) {
            isEnabled.toggle()
        }
    }
    
    // MARK: - Font Size Adjustments
    var sizeAdjustment: CGFloat {
        0
    }
    
    var letterSpacingMultiplier: CGFloat {
        1.0
    }
    
    var lineSpacingMultiplier: CGFloat {
        isEnabled ? 1.2 : 1.0
    }
    
    // MARK: - Font Weight Adjustments
    func adjustedWeight(_ weight: Font.Weight) -> Font.Weight {
        guard isEnabled else { return weight }
        switch weight {
        case .regular: return .medium
        case .medium: return .semibold
        case .semibold: return .bold
        case .bold: return .heavy
        default: return weight
        }
    }
    
    // MARK: - Dyslexia Font
    /// Returns OpenDyslexic font when enabled, nil otherwise
    func font(name: String, size: CGFloat) -> Font? {
        guard isEnabled else { return nil }
        return .custom(name, size: size)
    }
    
    /// Returns the appropriate font (OpenDyslexic or system) for the given size and weight
    func font(size: CGFloat, weight: Font.Weight) -> Font {
        guard isEnabled else {
            return .system(size: size, weight: weight, design: .rounded)
        }
        let adjustedSize = size + sizeAdjustment
        let fontName: String
        switch weight {
        case .bold, .semibold, .heavy:
            fontName = Self.openDyslexicBold
        default:
            fontName = Self.openDyslexicRegular
        }
        return .custom(fontName, size: adjustedSize)
    }
}

// MARK: - Themed Background Decorator
struct ThemedBackground: View {
    @ObservedObject var themeManager = ThemeManager.shared
    let showDecorations: Bool
    
    init(showDecorations: Bool = true) {
        self.showDecorations = showDecorations
    }
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: themeManager.colors.backgroundGradient,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            // Theme-specific decorations
            if showDecorations {
                decorations
            }
        }
        .ignoresSafeArea()
    }
    
    @ViewBuilder
    private var decorations: some View {
        switch themeManager.currentTheme {
        case .candy:
            CandyDecorations()
        case .rainbow:
            RainbowDecorations()
        case .jungle:
            JungleDecorations()
        case .space:
            SpaceDecorations()
        }
    }
}

// MARK: - Candy Land Decorations
struct CandyDecorations: View {
    @State private var bounce = false
    
    private let icons = ["heart.fill", "star.fill", "circle.fill", "sparkle"]
    private let candyColors: [Color] = [Color(hex: "FF69B4"), Color(hex: "FFD700"), Color(hex: "FF6B6B"), Color(hex: "AA96DA"), Color(hex: "4ECDC4")]
    
    var body: some View {
        GeometryReader { geometry in
            let w = geometry.size.width
            let h = geometry.size.height
            ZStack {
                // Floating candies with deterministic positions
                ForEach(0..<12, id: \.self) { index in
                    let x = 40 + CGFloat(index % 4) * (w - 80) / 3
                    let y = 80 + CGFloat(index / 4) * (h - 180) / 2
                    Image(systemName: icons[index % icons.count])
                        .font(AppTheme.Typography.font(size: 14 + CGFloat(index % 3) * 4, weight: .regular))
                        .foregroundColor(candyColors[index % candyColors.count].opacity(0.5))
                        .offset(y: bounce ? -18 : 18)
                        .position(x: x, y: y)
                }
                
                // Big lollipop - subtle pulse
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color(hex: "FF69B4"), Color(hex: "FF1493")],
                            center: .center,
                            startRadius: 0,
                            endRadius: DeviceLayout.scaled(30)
                        )
                    )
                    .frame(width: DeviceLayout.scaled(50), height: DeviceLayout.scaled(50))
                    .scaleEffect(bounce ? 1.05 : 0.95)
                    .position(x: w - DeviceLayout.scaled(45), y: DeviceLayout.scaled(80))
                    .opacity(0.6)
                
                // Cupcake - gentle float
                Image(systemName: "birthday.cake.fill")
                    .font(AppTheme.Typography.font(size: 40, weight: .regular))
                    .foregroundColor(Color(hex: "FFB6C1").opacity(0.5))
                    .offset(y: bounce ? -8 : 8)
                    .position(x: DeviceLayout.scaled(45), y: h - DeviceLayout.scaled(100))
            }
        }
        .animation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true), value: bounce)
        .onAppear { bounce = true }
    }
}

// MARK: - Rainbow World Decorations
struct RainbowDecorations: View {
    @State private var sparkle = false
    
    private let rainbowColors: [Color] = [Color(hex: "FF6B6B"), Color(hex: "FFA94D"), Color(hex: "FFE66D"), Color(hex: "69DB7C"), Color(hex: "74C0FC"), Color(hex: "DA77F2")]
    
    var body: some View {
        GeometryReader { geometry in
            let w = geometry.size.width
            let h = geometry.size.height
            ZStack {
                // Rainbow arc at top
                RainbowArc()
                    .stroke(lineWidth: DeviceLayout.scaled(8))
                    .frame(width: DeviceLayout.scaled(200), height: DeviceLayout.scaled(100))
                    .position(x: w - DeviceLayout.scaled(100), y: DeviceLayout.scaled(60))
                    .opacity(0.4)
                
                // Sparkles with deterministic positions - scale and opacity pulse
                ForEach(0..<15, id: \.self) { index in
                    let x = 30 + CGFloat(index % 5) * (w - 60) / 4
                    let y = 100 + CGFloat(index / 5) * (h - 200) / 2
                    Image(systemName: "sparkle")
                        .font(AppTheme.Typography.font(size: 14 + CGFloat(index % 3) * 4, weight: .regular))
                        .foregroundColor(rainbowColors[index % rainbowColors.count].opacity(sparkle ? 0.85 : 0.25))
                        .scaleEffect(sparkle ? 1.2 : 0.9)
                        .position(x: x, y: y)
                }
                
                // Sun - gentle pulse
                Image(systemName: "sun.max.fill")
                    .font(AppTheme.Typography.font(size: 50, weight: .regular))
                    .foregroundColor(Color(hex: "FFD93D").opacity(0.5))
                    .scaleEffect(sparkle ? 1.08 : 0.95)
                    .position(x: DeviceLayout.scaled(50), y: DeviceLayout.scaled(70))
                
                // Cloud - subtle float
                Image(systemName: "cloud.fill")
                    .font(AppTheme.Typography.font(size: 35, weight: .regular))
                    .foregroundColor(Color.white.opacity(0.7))
                    .offset(x: sparkle ? 6 : -6)
                    .position(x: w - DeviceLayout.scaled(60), y: h - DeviceLayout.scaled(120))
            }
        }
        .animation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true), value: sparkle)
        .onAppear { sparkle = true }
    }
}

// MARK: - Rainbow Arc Shape
struct RainbowArc: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.maxY)
        path.addArc(center: center, radius: rect.width / 2, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
        return path
    }
}

extension RainbowArc {
    func stroke(lineWidth: CGFloat) -> some View {
        let offset: CGFloat = DeviceLayout.scaled(8)
        return ZStack {
            self.stroke(Color(hex: "FF6B6B"), lineWidth: lineWidth).offset(y: 0)
            self.stroke(Color(hex: "FFA94D"), lineWidth: lineWidth).offset(y: offset)
            self.stroke(Color(hex: "FFE66D"), lineWidth: lineWidth).offset(y: offset * 2)
            self.stroke(Color(hex: "69DB7C"), lineWidth: lineWidth).offset(y: offset * 3)
            self.stroke(Color(hex: "74C0FC"), lineWidth: lineWidth).offset(y: offset * 4)
            self.stroke(Color(hex: "DA77F2"), lineWidth: lineWidth).offset(y: offset * 5)
        }
    }
}

// MARK: - Space Explorer Decorations
struct SpaceDecorations: View {
    @State private var twinkle = false
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Stars (scattered)
                ForEach(0..<30, id: \.self) { index in
                    Circle()
                        .fill(Color.white.opacity(twinkle ? 0.9 : 0.4))
                        .frame(width: CGFloat.random(in: 2...4), height: CGFloat.random(in: 2...4))
                        .position(
                            x: CGFloat.random(in: 0...max(1, geometry.size.width)),
                            y: CGFloat.random(in: 0...max(1, geometry.size.height))
                        )
                }
                
                // Large decorative elements
                Image(systemName: "moon.stars.fill")
                    .font(AppTheme.Typography.font(size: 45, weight: .regular))
                    .foregroundColor(Color(hex: "FFD700").opacity(0.5))
                    .position(x: geometry.size.width - DeviceLayout.scaled(55), y: DeviceLayout.scaled(80))
                
                Image(systemName: "sparkle")
                    .font(AppTheme.Typography.font(size: 28, weight: .regular))
                    .foregroundColor(Color(hex: "00D4FF").opacity(0.6))
                    .position(x: DeviceLayout.scaled(50), y: DeviceLayout.scaled(90))
                
                Image(systemName: "cloud.moon.fill")
                    .font(AppTheme.Typography.font(size: 35, weight: .regular))
                    .foregroundColor(Color(hex: "9D4EDD").opacity(0.4))
                    .position(x: geometry.size.width - DeviceLayout.scaled(80), y: geometry.size.height - DeviceLayout.scaled(120))
                
                Image(systemName: "star.fill")
                    .font(AppTheme.Typography.font(size: 22, weight: .regular))
                    .foregroundColor(Color(hex: "FF6B9D").opacity(0.5))
                    .position(x: DeviceLayout.scaled(70), y: geometry.size.height - DeviceLayout.scaled(180))
                
                Image(systemName: "bolt.fill")
                    .font(AppTheme.Typography.font(size: 20, weight: .regular))
                    .foregroundColor(Color(hex: "00FFC8").opacity(0.4))
                    .position(x: geometry.size.width - DeviceLayout.scaled(45), y: geometry.size.height - DeviceLayout.scaled(90))
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 4.0).repeatForever(autoreverses: true)) {
                twinkle.toggle()
            }
        }
    }
}

// MARK: - Jungle Safari Decorations
struct JungleDecorations: View {
    @State private var sway = false
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Jungle leaves
                ForEach(0..<10, id: \.self) { index in
                    Image(systemName: "leaf.fill")
                        .font(AppTheme.Typography.font(size: CGFloat.random(in: 20...35), weight: .regular))
                        .foregroundColor(Color(hex: "32CD32").opacity(Double.random(in: 0.3...0.5)))
                        .rotationEffect(.degrees(Double.random(in: -45...45) + (sway ? 3 : -3)))
                        .position(
                            x: CGFloat.random(in: 0...max(1, geometry.size.width)),
                            y: CGFloat.random(in: 0...max(1, geometry.size.height))
                        )
                }
                
                // Lion pawprint
                Image(systemName: "pawprint.fill")
                    .font(AppTheme.Typography.font(size: 40, weight: .regular))
                    .foregroundColor(Color(hex: "FF8C00").opacity(0.4))
                    .position(x: geometry.size.width - DeviceLayout.scaled(50), y: DeviceLayout.scaled(100))
                
                // Monkey
                Image(systemName: "hare.fill")
                    .font(AppTheme.Typography.font(size: 30, weight: .regular))
                    .foregroundColor(Color(hex: "8B4513").opacity(0.4))
                    .position(x: DeviceLayout.scaled(40), y: geometry.size.height - DeviceLayout.scaled(150))
                
                // Parrot/Bird
                Image(systemName: "bird.fill")
                    .font(AppTheme.Typography.font(size: 28, weight: .regular))
                    .foregroundColor(Color(hex: "FF6347").opacity(0.5))
                    .position(x: geometry.size.width - DeviceLayout.scaled(70), y: geometry.size.height - DeviceLayout.scaled(200))
                
                // Banana
                Image(systemName: "moon.fill")
                    .font(AppTheme.Typography.font(size: 25, weight: .regular))
                    .foregroundColor(Color(hex: "FFD700").opacity(0.5))
                    .rotationEffect(.degrees(-30))
                    .position(x: DeviceLayout.scaled(60), y: DeviceLayout.scaled(90))
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 5.0).repeatForever(autoreverses: true)) {
                sway.toggle()
            }
        }
    }
}

// MARK: - Theme Preview Card
struct ThemePreviewCard: View {
    let theme: AppThemeType
    let isSelected: Bool
    let action: () -> Void
    
    @ObservedObject var themeManager = ThemeManager.shared
    
    private var previewColors: ThemeColors {
        switch theme {
        case .candy:
            return ThemeColors(
                background: Color(hex: "FFF0F5"),
                backgroundGradient: [Color(hex: "FFB6C1"), Color(hex: "DDA0DD")],
                cardBackground: Color.white,
                secondaryBackground: Color(hex: "FFE4EC"),
                primary: Color(hex: "FF69B4"),
                primaryDark: Color(hex: "FF1493"),
                accent: Color(hex: "FFD700"),
                accentLight: Color(hex: "FFFACD"),
                syllableColors: [Color(hex: "FF6B6B"), Color(hex: "4ECDC4"), Color(hex: "FFE66D")],
                success: Color(hex: "7ED957"),
                successLight: Color(hex: "C5F9A8"),
                warning: Color(hex: "FFB347"),
                error: Color(hex: "FF6B6B"),
                errorLight: Color(hex: "FFB3B3"),
                textPrimary: Color(hex: "5D3A6B"),
                textSecondary: Color(hex: "8B5A8B"),
                textMuted: Color(hex: "C4A8C4"),
                streak: Color(hex: "FF6B35"),
                gold: Color(hex: "FFD700"),
                silver: Color(hex: "C0C0C0"),
                bronze: Color(hex: "CD7F32")
            )
        case .rainbow:
            return ThemeColors(
                background: Color(hex: "F0F8FF"),
                backgroundGradient: [Color(hex: "FFE5E5"), Color(hex: "E3F2FD")],
                cardBackground: Color.white,
                secondaryBackground: Color(hex: "FFF9C4"),
                primary: Color(hex: "FF6F61"),
                primaryDark: Color(hex: "E54B4B"),
                accent: Color(hex: "00C9A7"),
                accentLight: Color(hex: "B2FFED"),
                syllableColors: [Color(hex: "FF6B6B"), Color(hex: "FFE66D"), Color(hex: "69DB7C")],
                success: Color(hex: "51CF66"),
                successLight: Color(hex: "B2F2BB"),
                warning: Color(hex: "FFC078"),
                error: Color(hex: "FF6B6B"),
                errorLight: Color(hex: "FFC9C9"),
                textPrimary: Color(hex: "2D3436"),
                textSecondary: Color(hex: "636E72"),
                textMuted: Color(hex: "B2BEC3"),
                streak: Color(hex: "FF6B35"),
                gold: Color(hex: "FFD700"),
                silver: Color(hex: "C0C0C0"),
                bronze: Color(hex: "CD7F32")
            )
        case .jungle:
            return ThemeColors(
                background: Color(hex: "F0FFF0"),
                backgroundGradient: [Color(hex: "98FB98"), Color(hex: "8FBC8F")],
                cardBackground: Color.white,
                secondaryBackground: Color(hex: "D4EDDA"),
                primary: Color(hex: "2E8B57"),
                primaryDark: Color(hex: "228B22"),
                accent: Color(hex: "FF8C00"),
                accentLight: Color(hex: "FFDAB9"),
                syllableColors: [Color(hex: "32CD32"), Color(hex: "FF8C00"), Color(hex: "FFD700")],
                success: Color(hex: "32CD32"),
                successLight: Color(hex: "90EE90"),
                warning: Color(hex: "FFA500"),
                error: Color(hex: "FF6347"),
                errorLight: Color(hex: "FFA07A"),
                textPrimary: Color(hex: "2F4F4F"),
                textSecondary: Color(hex: "556B2F"),
                textMuted: Color(hex: "8FBC8F"),
                streak: Color(hex: "FF6B35"),
                gold: Color(hex: "FFD700"),
                silver: Color(hex: "C0C0C0"),
                bronze: Color(hex: "CD7F32")
            )
        case .space:
            return ThemeColors(
                background: Color(hex: "0A0E27"),
                backgroundGradient: [Color(hex: "0A0E27"), Color(hex: "1A1F3A"), Color(hex: "2D1B4E")],
                cardBackground: Color(hex: "1E2642"),
                secondaryBackground: Color(hex: "162044"),
                primary: Color(hex: "00D4FF"),
                primaryDark: Color(hex: "00A8CC"),
                accent: Color(hex: "FFD700"),
                accentLight: Color(hex: "FFF8E7"),
                syllableColors: [Color(hex: "00D4FF"), Color(hex: "FF6B9D"), Color(hex: "FFD700")],
                success: Color(hex: "38FF9A"),
                successLight: Color(hex: "7AFFC4"),
                warning: Color(hex: "FFB347"),
                error: Color(hex: "FF6B6B"),
                errorLight: Color(hex: "FFB3B3"),
                textPrimary: Color(hex: "FFFFFF"),
                textSecondary: Color(hex: "B8C5D6"),
                textMuted: Color(hex: "6B7A8F"),
                streak: Color(hex: "FF6B35"),
                gold: Color(hex: "FFD700"),
                silver: Color(hex: "C0C0C0"),
                bronze: Color(hex: "CD7F32")
            )
        }
    }
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: DeviceLayout.scaled(12)) {
                // Preview
                ZStack {
                    RoundedRectangle(cornerRadius: DeviceLayout.scaled(12))
                        .fill(
                            LinearGradient(
                                colors: previewColors.backgroundGradient,
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    // Theme icon
                    Image(systemName: theme.icon)
                        .font(AppTheme.Typography.font(size: 32, weight: .regular))
                        .foregroundColor(previewColors.accent)
                    
                    // Syllable color dots
                    HStack(spacing: DeviceLayout.scaled(4)) {
                        ForEach(0..<3, id: \.self) { index in
                            Circle()
                                .fill(previewColors.syllableColors[index])
                                .frame(width: DeviceLayout.scaled(8), height: DeviceLayout.scaled(8))
                        }
                    }
                    .position(x: DeviceLayout.scaled(50), y: DeviceLayout.scaled(85))
                }
                .frame(height: DeviceLayout.scaled(100))
                .overlay(
                    RoundedRectangle(cornerRadius: DeviceLayout.scaled(12))
                        .stroke(isSelected ? previewColors.primary : Color.clear, lineWidth: 3)
                )
                
                // Label
                VStack(spacing: DeviceLayout.scaled(4)) {
                    Text(theme.rawValue)
                        .font(AppTheme.Typography.font(size: 14, weight: .semibold))
                        .foregroundColor(themeManager.colors.textPrimary)
                    
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(AppTheme.Typography.font(size: 16, weight: .regular))
                            .foregroundColor(themeManager.colors.primary)
                    }
                }
            }
        }
        .buttonStyle(FeedbackPlainButtonStyle())
    }
}
