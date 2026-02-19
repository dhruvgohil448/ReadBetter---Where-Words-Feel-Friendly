import SwiftUI

// MARK: - Accessibility Helpers
@MainActor
struct AccessibilityHelpers {
    
    // MARK: - Accessibility Announcements
    static func announce(_ message: String) {
        UIAccessibility.post(notification: .announcement, argument: message)
    }
    
    static func announceScreenChange(_ message: String? = nil) {
        UIAccessibility.post(notification: .screenChanged, argument: message)
    }
    
    static func announceLayoutChange(_ message: String? = nil) {
        UIAccessibility.post(notification: .layoutChanged, argument: message)
    }
}

// MARK: - Accessibility View Modifiers
extension View {
    
    /// Adds comprehensive accessibility support for interactive elements
    func accessibleButton(label: String, hint: String? = nil) -> some View {
        self
            .accessibilityLabel(label)
            .accessibilityHint(hint ?? "")
            .accessibilityAddTraits(.isButton)
    }
    
    /// Makes an element announce its state changes
    func accessibleState(_ state: String) -> some View {
        self
            .accessibilityValue(state)
    }
    
    /// Adds accessibility support for progress indicators
    func accessibleProgress(value: Double, total: Double = 1.0, label: String) -> some View {
        self
            .accessibilityLabel(label)
            .accessibilityValue("\(Int(value / total * 100)) percent")
    }
    
    /// Groups child views for VoiceOver navigation
    func accessibleGroup(label: String) -> some View {
        self
            .accessibilityElement(children: .combine)
            .accessibilityLabel(label)
    }
    
    /// Hides decorative elements from accessibility
    func accessibleHidden() -> some View {
        self
            .accessibilityHidden(true)
    }
    
}

// Note: accessibleActions removed due to Swift type system limitations
// Use .accessibilityAction(named:_:) directly on views instead

// MARK: - Accessibility Action
struct AccessibilityAction {
    let name: String
    let action: () -> Void
}

// MARK: - Dynamic Type Support
private func _scaledFontSize(for style: Font.TextStyle) -> CGFloat {
    switch style {
    case .largeTitle: return 34
    case .title: return 28
    case .title2: return 22
    case .title3: return 20
    case .headline: return 17
    case .body: return 17
    case .callout: return 16
    case .subheadline: return 15
    case .footnote: return 13
    case .caption: return 12
    case .caption2: return 11
    @unknown default: return 17
    }
}

extension View {
    
    /// Scales content based on Dynamic Type size; respects dyslexia font toggle
    func scaledFont(_ style: Font.TextStyle = .body) -> some View {
        let size = _scaledFontSize(for: style)
        let weight: Font.Weight = (style == .headline || style == .title || style == .title2 || style == .title3) ? .semibold : .regular
        return self.font(AppTheme.Typography.font(size: size, weight: weight))
    }
    
    /// Provides alternative layout for larger text sizes
    @ViewBuilder
    func adaptiveStack<Content: View>(
        horizontalAlignment: HorizontalAlignment = .center,
        verticalAlignment: VerticalAlignment = .center,
        spacing: CGFloat = 8,
        @ViewBuilder content: () -> Content
    ) -> some View {
        ViewThatFits {
            HStack(alignment: verticalAlignment, spacing: spacing, content: content)
            VStack(alignment: horizontalAlignment, spacing: spacing, content: content)
        }
    }
}

// MARK: - Reduced Motion Support
extension View {
    
    /// Applies animation only if reduce motion is not enabled
    func animationIfAllowed<V: Equatable>(_ animation: Animation?, value: V) -> some View {
        self.modifier(ReducedMotionAnimation(animation: animation, value: value))
    }
}

struct ReducedMotionAnimation<V: Equatable>: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let animation: Animation?
    let value: V
    
    func body(content: Content) -> some View {
        content
            .animation(reduceMotion ? nil : animation, value: value)
    }
}

// MARK: - High Contrast Support
extension View {
    
    /// Increases contrast for accessibility
    func highContrastBorder(color: Color = AppTheme.Colors.textPrimary, width: CGFloat = 2) -> some View {
        self.modifier(HighContrastBorder(color: color, width: width))
    }
}

struct HighContrastBorder: ViewModifier {
    @Environment(\.accessibilityDifferentiateWithoutColor) private var differentiateWithoutColor
    let color: Color
    let width: CGFloat
    
    func body(content: Content) -> some View {
        content
            .overlay {
                if differentiateWithoutColor {
                    RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium)
                        .stroke(color, lineWidth: width)
                }
            }
    }
}

// MARK: - Accessible Labels for Common Actions
struct AccessibilityLabels {
    // Reading actions
    static let hearWord = "Hear word pronunciation"
    static let hearSyllable = "Hear syllable pronunciation"
    static let splitWord = "Split word into syllables"
    static let nextWord = "Go to next word"
    static let previousWord = "Go to previous word"
    
    // Practice actions
    static let tryAgain = "Try again"
    static let getHelp = "Get help"
    
    // Navigation
    static let goBack = "Go back"
    static let close = "Close"
    static let openMenu = "Open menu"
    
    // Progress
    static func progress(current: Int, total: Int) -> String {
        "Progress: \(current) of \(total)"
    }
    
    static func streak(days: Int) -> String {
        days == 1 ? "1 day streak" : "\(days) days streak"
    }
    
    static func points(count: Int) -> String {
        count == 1 ? "1 point" : "\(count) points"
    }
}

// MARK: - Minimum Touch Target
extension View {
    
    /// Ensures minimum touch target size for accessibility (44x44pt)
    func minimumTouchTarget() -> some View {
        self
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
    }
}

// MARK: - Focus State for Accessibility
struct FocusableView<Content: View>: View {
    let content: Content
    @FocusState private var isFocused: Bool
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        content
            .focused($isFocused)
            .overlay {
                if isFocused {
                    RoundedRectangle(cornerRadius: AppTheme.CornerRadius.small)
                        .stroke(AppTheme.Colors.primary, lineWidth: 3)
                }
            }
    }
}

// MARK: - Semantic Colors for Color Blindness
extension AppTheme.Colors {
    // These colors have been chosen to be distinguishable
    // for common forms of color blindness
    
    static let semanticSuccess = Color(hex: "2E7D32") // Green with good contrast
    static let semanticWarning = Color(hex: "F57C00") // Orange with pattern backup
    static let semanticError = Color(hex: "C62828")   // Red with distinct pattern
    static let semanticInfo = Color(hex: "1565C0")    // Blue for information
}
