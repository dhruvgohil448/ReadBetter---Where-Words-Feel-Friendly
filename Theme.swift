import SwiftUI

// MARK: - Color Extension for Hex Support
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - App Theme
struct AppTheme {
    
    // Reference to the shared theme manager
    @MainActor
    private static var themeColors: ThemeColors {
        ThemeManager.shared.colors
    }
    
    // MARK: - Colors (Dynamic based on current theme)
    @MainActor
    struct Colors {
        // Background colors
        static var background: Color { ThemeManager.shared.colors.background }
        static var backgroundGradient: [Color] { ThemeManager.shared.colors.backgroundGradient }
        static var cardBackground: Color { ThemeManager.shared.colors.cardBackground }
        static var secondaryBackground: Color { ThemeManager.shared.colors.secondaryBackground }
        
        // Primary colors
        static var primary: Color { ThemeManager.shared.colors.primary }
        static var primaryDark: Color { ThemeManager.shared.colors.primaryDark }
        static var accent: Color { ThemeManager.shared.colors.accent }
        static var accentLight: Color { ThemeManager.shared.colors.accentLight }
        
        // Syllable colors - theme-specific
        static var syllableColors: [Color] { ThemeManager.shared.colors.syllableColors }
        
        // Feedback colors
        static var success: Color { ThemeManager.shared.colors.success }
        static var successLight: Color { ThemeManager.shared.colors.successLight }
        static var warning: Color { ThemeManager.shared.colors.warning }
        static var error: Color { ThemeManager.shared.colors.error }
        static var errorLight: Color { ThemeManager.shared.colors.errorLight }
        
        // Text colors
        static var textPrimary: Color { ThemeManager.shared.colors.textPrimary }
        static var textSecondary: Color { ThemeManager.shared.colors.textSecondary }
        static var textMuted: Color { ThemeManager.shared.colors.textMuted }
        
        // Special
        static var streak: Color { ThemeManager.shared.colors.streak }
        static var gold: Color { ThemeManager.shared.colors.gold }
        static var silver: Color { ThemeManager.shared.colors.silver }
        static var bronze: Color { ThemeManager.shared.colors.bronze }
    }
    
    // MARK: - Typography
    @MainActor
    struct Typography {
        // Uses OpenDyslexic fonts when dyslexia mode is enabled, system rounded otherwise
        private static var dyslexiaManager: DyslexiaManager { DyslexiaManager.shared }
        
        static func title(_ size: CGFloat = 32) -> Font {
            dyslexiaManager.font(size: size, weight: .bold)
        }
        
        static func heading(_ size: CGFloat = 24) -> Font {
            dyslexiaManager.font(size: size, weight: .semibold)
        }
        
        static func body(_ size: CGFloat = 18) -> Font {
            dyslexiaManager.font(size: size, weight: .medium)
        }
        
        static func caption(_ size: CGFloat = 14) -> Font {
            dyslexiaManager.font(size: size, weight: .regular)
        }
        
        static func wordDisplay(_ size: CGFloat = 48) -> Font {
            dyslexiaManager.font(size: size, weight: .bold)
        }
        
        static func syllable(_ size: CGFloat = 36) -> Font {
            dyslexiaManager.font(size: size, weight: .semibold)
        }
        
        /// Font for any size/weight - respects dyslexia toggle app-wide
        static func font(size: CGFloat, weight: Font.Weight = .regular) -> Font {
            dyslexiaManager.font(size: size, weight: weight)
        }
    }
    
    // MARK: - Spacing
    @MainActor
    struct Spacing {
        private static var dyslexiaManager: DyslexiaManager { DyslexiaManager.shared }
        
        // Letter spacing for dyslexia-friendly text (enhanced when dyslexia mode is on)
        static var letterSpacingSmall: CGFloat { 1.5 * dyslexiaManager.letterSpacingMultiplier }
        static var letterSpacingMedium: CGFloat { 2.5 * dyslexiaManager.letterSpacingMultiplier }
        static var letterSpacingLarge: CGFloat { 4.0 * dyslexiaManager.letterSpacingMultiplier }
        
        // Line spacing (enhanced when dyslexia mode is on)
        static var lineSpacingSmall: CGFloat { 6 * dyslexiaManager.lineSpacingMultiplier }
        static var lineSpacingMedium: CGFloat { 10 * dyslexiaManager.lineSpacingMultiplier }
        static var lineSpacingLarge: CGFloat { 14 * dyslexiaManager.lineSpacingMultiplier }
        
        // Layout spacing (fixed values)
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
    }
    
    // MARK: - Corner Radius
    struct CornerRadius {
        static let small: CGFloat = 8
        static let medium: CGFloat = 12
        static let large: CGFloat = 20
        static let extraLarge: CGFloat = 28
        static let pill: CGFloat = 100
    }
    
    // MARK: - Shadows
    struct Shadows {
        static let small = (color: Color.black.opacity(0.05), radius: CGFloat(4), x: CGFloat(0), y: CGFloat(2))
        static let medium = (color: Color.black.opacity(0.08), radius: CGFloat(8), x: CGFloat(0), y: CGFloat(4))
        static let large = (color: Color.black.opacity(0.12), radius: CGFloat(16), x: CGFloat(0), y: CGFloat(8))
    }
    
    // MARK: - Animation
    struct Animation {
        static let quick = SwiftUI.Animation.easeOut(duration: 0.2)
        static let standard = SwiftUI.Animation.easeInOut(duration: 0.3)
        static let smooth = SwiftUI.Animation.easeInOut(duration: 0.5)
        static let spring = SwiftUI.Animation.spring(response: 0.4, dampingFraction: 0.7)
        static let bouncy = SwiftUI.Animation.spring(response: 0.5, dampingFraction: 0.6)
        static let gentle = SwiftUI.Animation.spring(response: 0.6, dampingFraction: 0.8)
    }
    
    // MARK: - Haptics
    @MainActor
    struct Haptics {
        static func light() {
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred()
        }
        
        static func medium() {
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
        }
        
        static func success() {
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        }
        
        static func warning() {
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.warning)
        }
        
        static func error() {
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.error)
        }
        
        static func selection() {
            let generator = UISelectionFeedbackGenerator()
            generator.selectionChanged()
        }
    }
}

// MARK: - View Modifiers
struct CardStyle: ViewModifier {
    var padding: CGFloat = AppTheme.Spacing.md
    @ObservedObject var themeManager = ThemeManager.shared
    
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(themeManager.colors.cardBackground)
            .cornerRadius(AppTheme.CornerRadius.large)
            .shadow(
                color: AppTheme.Shadows.medium.color,
                radius: AppTheme.Shadows.medium.radius,
                x: AppTheme.Shadows.medium.x,
                y: AppTheme.Shadows.medium.y
            )
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    var isEnabled: Bool = true
    @ObservedObject var themeManager = ThemeManager.shared
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppTheme.Typography.body())
            .foregroundColor(.white)
            .padding(.horizontal, AppTheme.Spacing.lg)
            .padding(.vertical, AppTheme.Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium)
                    .fill(isEnabled ? themeManager.colors.primary : themeManager.colors.textMuted)
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(AppTheme.Animation.quick, value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    @ObservedObject var themeManager = ThemeManager.shared
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppTheme.Typography.body())
            .foregroundColor(themeManager.colors.primary)
            .padding(.horizontal, AppTheme.Spacing.lg)
            .padding(.vertical, AppTheme.Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium)
                    .stroke(themeManager.colors.primary, lineWidth: 2)
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(AppTheme.Animation.quick, value: configuration.isPressed)
    }
}

struct AccentButtonStyle: ButtonStyle {
    @ObservedObject var themeManager = ThemeManager.shared
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppTheme.Typography.body())
            .foregroundColor(.white)
            .padding(.horizontal, AppTheme.Spacing.lg)
            .padding(.vertical, AppTheme.Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium)
                    .fill(themeManager.colors.accent)
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(AppTheme.Animation.quick, value: configuration.isPressed)
    }
}

// MARK: - View Extensions
extension View {
    func cardStyle(padding: CGFloat = AppTheme.Spacing.md) -> some View {
        modifier(CardStyle(padding: padding))
    }
    
    func dyslexiaText(spacing: CGFloat = AppTheme.Spacing.letterSpacingMedium) -> some View {
        self.tracking(spacing)
    }
    
    /// Apply themed background with optional decorations
    func themedBackground(showDecorations: Bool = true) -> some View {
        self.background(ThemedBackground(showDecorations: showDecorations))
    }
}
