import SwiftUI
import UIKit

// MARK: - Layout Metrics (orientation-aware scaling)
@MainActor
final class LayoutMetrics: ObservableObject {
    static let shared = LayoutMetrics()
    
    /// Nonisolated scale for use in layout/types that can't be @MainActor (avoids linker issues)
    nonisolated(unsafe) static var scaleForLayout: CGFloat = 1.0
    /// Nonisolated isPad for DeviceLayout (avoids MainActor isolation)
    nonisolated(unsafe) static var isPadForLayout: Bool = false
    
    @Published var scale: CGFloat = 1.0
    @Published var contentMaxWidth: CGFloat = .infinity
    @Published var isLandscape: Bool = false
    @Published var availableWidth: CGFloat = 0
    
    private init() {
        var size = UIScreen.main.bounds.size
        if size.width <= 0 || size.height <= 0 {
            size = CGSize(width: 390, height: 844)
        }
        Self.isPadForLayout = UIDevice.current.userInterfaceIdiom == .pad
        update(size: size)
    }
    
    /// Effective width for content (accounts for contentMaxWidth constraint)
    var effectiveContentWidth: CGFloat {
        if contentMaxWidth == .infinity { return availableWidth }
        return min(availableWidth, contentMaxWidth)
    }
    
    func update(size: CGSize) {
        availableWidth = size.width
        isLandscape = size.width > size.height
        let isPad = UIDevice.current.userInterfaceIdiom == .pad
        Self.isPadForLayout = isPad
        
        let newScale: CGFloat
        if isPad {
            // Larger scale on iPad for dyslexia accessibility: clearer, more readable words and buttons
            newScale = isLandscape ? 1.4 : 1.5
        } else {
            newScale = 1.0
        }
        contentMaxWidth = .infinity
        scale = newScale
        Self.scaleForLayout = newScale
    }
}

// MARK: - Device Layout (reads from LayoutMetrics) - named DeviceLayout to avoid shadowing SwiftUI.Layout
struct DeviceLayout {
    /// Cached from LayoutMetrics.update() to avoid MainActor isolation
    static var isPad: Bool { LayoutMetrics.isPadForLayout }
    /// Scale factor for typography, spacing, and dimensions (orientation-aware on iPad)
    static var scale: CGFloat { LayoutMetrics.scaleForLayout }
    /// Scale a value for device (e.g., DeviceLayout.scaled(56) for icon sizes)
    static func scaled(_ value: CGFloat) -> CGFloat { value * scale }
}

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
            dyslexiaManager.font(size: size * DeviceLayout.scale, weight: .bold)
        }
        
        static func heading(_ size: CGFloat = 24) -> Font {
            dyslexiaManager.font(size: size * DeviceLayout.scale, weight: .semibold)
        }
        
        static func body(_ size: CGFloat = 18) -> Font {
            dyslexiaManager.font(size: size * DeviceLayout.scale, weight: .medium)
        }
        
        static func caption(_ size: CGFloat = 14) -> Font {
            dyslexiaManager.font(size: size * DeviceLayout.scale, weight: .regular)
        }
        
        static func wordDisplay(_ size: CGFloat = 48) -> Font {
            dyslexiaManager.font(size: size * DeviceLayout.scale, weight: .bold)
        }
        
        static func syllable(_ size: CGFloat = 36) -> Font {
            dyslexiaManager.font(size: size * DeviceLayout.scale, weight: .semibold)
        }
        
        /// Font for any size/weight - respects dyslexia toggle app-wide
        static func font(size: CGFloat, weight: Font.Weight = .regular) -> Font {
            dyslexiaManager.font(size: size * DeviceLayout.scale, weight: weight)
        }
    }
    
    // MARK: - Spacing
    @MainActor
    struct Spacing {
        private static var dyslexiaManager: DyslexiaManager { DyslexiaManager.shared }
        
        // Letter spacing for dyslexia-friendly text (enhanced when dyslexia mode is on)
        static var letterSpacingSmall: CGFloat { 1.5 * dyslexiaManager.letterSpacingMultiplier * DeviceLayout.scale }
        static var letterSpacingMedium: CGFloat { 2.5 * dyslexiaManager.letterSpacingMultiplier * DeviceLayout.scale }
        static var letterSpacingLarge: CGFloat { 4.0 * dyslexiaManager.letterSpacingMultiplier * DeviceLayout.scale }
        
        // Line spacing (enhanced when dyslexia mode is on)
        static var lineSpacingSmall: CGFloat { 6 * dyslexiaManager.lineSpacingMultiplier * DeviceLayout.scale }
        static var lineSpacingMedium: CGFloat { 10 * dyslexiaManager.lineSpacingMultiplier * DeviceLayout.scale }
        static var lineSpacingLarge: CGFloat { 14 * dyslexiaManager.lineSpacingMultiplier * DeviceLayout.scale }
        
        // Layout spacing (scaled for iPad)
        static var xs: CGFloat { 4 * DeviceLayout.scale }
        static var sm: CGFloat { 8 * DeviceLayout.scale }
        static var md: CGFloat { 16 * DeviceLayout.scale }
        static var lg: CGFloat { 24 * DeviceLayout.scale }
        static var xl: CGFloat { 32 * DeviceLayout.scale }
        static var xxl: CGFloat { 48 * DeviceLayout.scale }
        
        /// Horizontal padding for main content - increased on iPhone when dyslexia font is on (OpenDyslexic is wider, prevents trailing cut-off)
        static var contentHorizontal: CGFloat {
            if !DeviceLayout.isPad && dyslexiaManager.isEnabled {
                return lg
            }
            return md
        }
        
        /// Horizontal padding for tab bar - slightly more on iPhone when dyslexia font is on so labels don't get cut
        static var tabBarHorizontal: CGFloat {
            if !DeviceLayout.isPad && dyslexiaManager.isEnabled {
                return md
            }
            return DeviceLayout.isPad ? md : sm
        }
        
        /// Horizontal padding for content-heavy screens (stories, reading) - extra space when dyslexia font is on
        static var contentHorizontalLarge: CGFloat {
            if !DeviceLayout.isPad && dyslexiaManager.isEnabled {
                return xl
            }
            return lg
        }
    }
    
    // MARK: - Corner Radius (uses scaleForLayout to avoid @MainActor linker issues)
    struct CornerRadius {
        static var small: CGFloat { 8 * LayoutMetrics.scaleForLayout }
        static var medium: CGFloat { 12 * LayoutMetrics.scaleForLayout }
        static var large: CGFloat { 20 * LayoutMetrics.scaleForLayout }
        static var extraLarge: CGFloat { 28 * LayoutMetrics.scaleForLayout }
        static var pill: CGFloat { 100 * LayoutMetrics.scaleForLayout }
    }
    
    // MARK: - Shadows (uses scaleForLayout to avoid @MainActor linker issues)
    struct Shadows {
        static var small: (color: Color, radius: CGFloat, x: CGFloat, y: CGFloat) {
            (Color.black.opacity(0.05), 4 * LayoutMetrics.scaleForLayout, 0, 2 * LayoutMetrics.scaleForLayout)
        }
        static var medium: (color: Color, radius: CGFloat, x: CGFloat, y: CGFloat) {
            (Color.black.opacity(0.08), 8 * LayoutMetrics.scaleForLayout, 0, 4 * LayoutMetrics.scaleForLayout)
        }
        static var large: (color: Color, radius: CGFloat, x: CGFloat, y: CGFloat) {
            (Color.black.opacity(0.12), 16 * LayoutMetrics.scaleForLayout, 0, 8 * LayoutMetrics.scaleForLayout)
        }
    }
    
    // MARK: - Icons (larger symbols app-wide for visibility)
    struct Icons {
        /// Multiplier for SF Symbol and icon font sizes so they are clearly visible
        static let scale: CGFloat = 1.3
    }
    
    // MARK: - Animation
    struct Animation {
        static let quick = SwiftUI.Animation.easeOut(duration: 0.2)
        static let standard = SwiftUI.Animation.easeInOut(duration: 0.3)
        static let smooth = SwiftUI.Animation.easeInOut(duration: 0.5)
        static let spring = SwiftUI.Animation.spring(response: 0.4, dampingFraction: 0.7)
        static let bouncy = SwiftUI.Animation.spring(response: 0.5, dampingFraction: 0.6)
        static let gentle = SwiftUI.Animation.spring(response: 0.6, dampingFraction: 0.8)
        /// Smooth navigation animation – no bounce, easeInOut
        static let navigation = SwiftUI.Animation.easeInOut(duration: 0.35)
    }
    
    // MARK: - Navigation Transitions
    @MainActor
    struct Transition {
        /// Scale + fade: content gently zooms in, no sliding. Elegant and smooth.
        static let screenPush = AnyTransition.asymmetric(
            insertion: .scale(scale: 0.92).combined(with: .opacity),
            removal: .scale(scale: 0.96).combined(with: .opacity)
        )
        /// Tab content: smooth fade when switching between tabs
        static let tabSwitch = AnyTransition.opacity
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

// MARK: - Card Border (consistent with Word of the Day)
extension View {
    /// Gold border overlay for cards, sections, and buttons. Use same corner radius as the view’s background.
    func cardBorder(cornerRadius: CGFloat) -> some View {
        overlay(
            RoundedRectangle(cornerRadius: cornerRadius)
                .stroke(AppTheme.Colors.gold.opacity(0.3), lineWidth: 1)
        )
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
            .cardBorder(cornerRadius: AppTheme.CornerRadius.large)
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
            .cardBorder(cornerRadius: AppTheme.CornerRadius.medium)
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
            .cardBorder(cornerRadius: AppTheme.CornerRadius.medium)
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(AppTheme.Animation.quick, value: configuration.isPressed)
    }
}

struct AccentButtonStyle: ButtonStyle {
    @ObservedObject var themeManager = ThemeManager.shared
    @ObservedObject private var dyslexiaManager = DyslexiaManager.shared
    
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
            .cardBorder(cornerRadius: AppTheme.CornerRadius.medium)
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
