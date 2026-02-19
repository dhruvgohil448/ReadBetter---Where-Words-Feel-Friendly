import SwiftUI

// MARK: - Glass Back Button (liquid glass / frosted glass style)
struct GlassBackButton: View {
    let action: () -> Void
    @ObservedObject private var themeManager = ThemeManager.shared
    
    var body: some View {
        Button(action: {
            AppTheme.Haptics.light()
            action()
        }) {
            Image(systemName: "chevron.left")
                .font(AppTheme.Typography.font(size: 20 * AppTheme.Icons.scale, weight: .semibold))
                .foregroundColor(themeManager.colors.textPrimary)
                .frame(width: DeviceLayout.scaled(44), height: DeviceLayout.scaled(44))
                .background(.ultraThinMaterial)
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(0.25), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 2)
        }
        .buttonStyle(FeedbackPlainButtonStyle())
        .accessibilityLabel("Go back")
    }
}

// MARK: - Dyslexia-Friendly Text
struct DyslexiaText: View {
    let text: String
    var size: CGFloat = 18
    var weight: Font.Weight = .medium
    var color: Color = AppTheme.Colors.textPrimary
    var letterSpacing: CGFloat = AppTheme.Spacing.letterSpacingMedium
    var lineSpacing: CGFloat = AppTheme.Spacing.lineSpacingMedium
    var alignment: TextAlignment = .leading
    
    var body: some View {
        Text(text)
            .font(AppTheme.Typography.font(size: size, weight: weight))
            .tracking(letterSpacing)
            .lineSpacing(lineSpacing)
            .foregroundColor(color)
            .multilineTextAlignment(alignment)
            .fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: - Dyslexia Font Toggle Button
struct DyslexiaToggleButton: View {
    @ObservedObject private var dyslexiaManager = DyslexiaManager.shared
    @ObservedObject private var themeManager = ThemeManager.shared
    
    /// Colors that contrast in both light and dark themes
    private var trackOff: Color { Color(.systemGray4) }
    private var strokeOff: Color { Color(.systemGray3) }
    
    var body: some View {
        Button(action: {
            AppTheme.Haptics.medium()
            withAnimation(AppTheme.Animation.spring) {
                dyslexiaManager.toggle()
            }
        }) {
            HStack(spacing: AppTheme.Spacing.sm) {
                // "Aa" only – high contrast in any theme
                Text("Aa")
                    .font(AppTheme.Typography.font(size: AppTheme.Icons.scale * 14, weight: .semibold))
                    .foregroundColor(dyslexiaManager.isEnabled ? .white : Color.primary)
                    .padding(.horizontal, AppTheme.Spacing.xs)
                    .padding(.vertical, 4)
                    .background(
                        RoundedRectangle(cornerRadius: AppTheme.CornerRadius.small)
                            .fill(dyslexiaManager.isEnabled ? themeManager.colors.accent : Color(.systemGray5))
                    )
                
                // Switch track – visible in any theme
                RoundedRectangle(cornerRadius: DeviceLayout.scaled(12))
                    .fill(dyslexiaManager.isEnabled ? themeManager.colors.accent : trackOff)
                    .frame(width: DeviceLayout.scaled(44), height: DeviceLayout.scaled(26))
                    .overlay(
                        RoundedRectangle(cornerRadius: DeviceLayout.scaled(10))
                            .stroke(dyslexiaManager.isEnabled ? themeManager.colors.accent.opacity(0.5) : strokeOff, lineWidth: 1)
                    )
                    .overlay(
                        Circle()
                            .fill(.white)
                            .frame(width: DeviceLayout.scaled(22), height: DeviceLayout.scaled(22))
                            .shadow(color: .black.opacity(0.3), radius: 1.5, x: 0, y: 1)
                            .offset(x: dyslexiaManager.isEnabled ? DeviceLayout.scaled(22) : 0),
                        alignment: .leading
                    )
            }
            .padding(.horizontal, AppTheme.Spacing.sm)
            .padding(.vertical, AppTheme.Spacing.xs)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium)
                    .fill(Color(.secondarySystemBackground))
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium)
                            .stroke(Color(.separator), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.06), radius: 4, x: 0, y: 2)
            )
        }
        .buttonStyle(FeedbackPlainButtonStyle())
        .accessibilityLabel(dyslexiaManager.isEnabled ? "Dyslexia font enabled" : "Dyslexia font disabled")
        .accessibilityHint("Double tap to toggle dyslexia-friendly fonts for the whole app")
    }
}

// MARK: - Feature Card (horizontal, for lists)
struct FeatureCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    var action: () -> Void
    
    var body: some View {
        Button(action: {
            AppTheme.Haptics.light()
            action()
        }) {
            HStack(spacing: AppTheme.Spacing.md) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.2))
                        .frame(width: DeviceLayout.scaled(56), height: DeviceLayout.scaled(56))
                    
                    Image(systemName: icon)
                        .font(AppTheme.Typography.font(size: 26 * AppTheme.Icons.scale, weight: .semibold))
                        .foregroundColor(color)
                }
                
                VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                    Text(title)
                        .font(AppTheme.Typography.heading(20))
                        .foregroundColor(AppTheme.Colors.textPrimary)
                        .minimumScaleFactor(0.8)
                        .lineLimit(1)
                    
                    Text(subtitle)
                        .font(AppTheme.Typography.caption())
                        .foregroundColor(AppTheme.Colors.textSecondary)
                        .minimumScaleFactor(0.8)
                        .lineLimit(2)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(AppTheme.Typography.font(size: 18 * AppTheme.Icons.scale, weight: .semibold))
                    .foregroundColor(AppTheme.Colors.textMuted)
            }
            .padding(AppTheme.Spacing.md)
            .background(AppTheme.Colors.cardBackground)
            .cornerRadius(AppTheme.CornerRadius.large)
            .cardBorder(cornerRadius: AppTheme.CornerRadius.large)
            .shadow(
                color: AppTheme.Shadows.medium.color,
                radius: AppTheme.Shadows.medium.radius,
                x: AppTheme.Shadows.medium.x,
                y: AppTheme.Shadows.medium.y
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Feature Grid Card (vertical layout for grid, responsive on iPhone & iPad)
struct FeatureGridCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    var action: () -> Void
    
    var body: some View {
        Button(action: {
            AppTheme.Haptics.light()
            action()
        }) {
            VStack(spacing: AppTheme.Spacing.sm) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.2))
                        .frame(width: DeviceLayout.scaled(DeviceLayout.isPad ? 56 : 44), height: DeviceLayout.scaled(DeviceLayout.isPad ? 56 : 44))
                    
                    Image(systemName: icon)
                        .font(AppTheme.Typography.font(size: (DeviceLayout.isPad ? 28 : 20) * AppTheme.Icons.scale, weight: .semibold))
                        .foregroundColor(color)
                }
                
                VStack(spacing: 2) {
                    Text(title)
                        .font(AppTheme.Typography.font(size: DeviceLayout.isPad ? 20 : 15, weight: .semibold))
                        .foregroundColor(AppTheme.Colors.textPrimary)
                        .minimumScaleFactor(0.7)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                    
                    Text(subtitle)
                        .font(AppTheme.Typography.caption(DeviceLayout.isPad ? 14 : 11))
                        .foregroundColor(AppTheme.Colors.textSecondary)
                        .minimumScaleFactor(0.75)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.vertical, DeviceLayout.isPad ? AppTheme.Spacing.lg : AppTheme.Spacing.md)
            .padding(.horizontal, DeviceLayout.isPad ? AppTheme.Spacing.md : AppTheme.Spacing.sm)
            .frame(maxWidth: .infinity, minHeight: DeviceLayout.isPad ? 200 : 120)
            .background(AppTheme.Colors.cardBackground)
            .cornerRadius(AppTheme.CornerRadius.large)
            .cardBorder(cornerRadius: AppTheme.CornerRadius.large)
            .shadow(
                color: AppTheme.Shadows.medium.color,
                radius: AppTheme.Shadows.medium.radius,
                x: AppTheme.Shadows.medium.x,
                y: AppTheme.Shadows.medium.y
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Primary Action Card (large, eye-catching card for main home actions)
struct PrimaryActionCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let ctaText: String
    let color: Color
    /// Optional gradient for card background. If nil, uses card background + color tint.
    var gradientColors: [Color]? = nil
    var action: () -> Void
    
    private var backgroundGradient: LinearGradient {
        if let gradientColors, gradientColors.count >= 2 {
            LinearGradient(
                colors: gradientColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        } else {
            LinearGradient(
                colors: [AppTheme.Colors.cardBackground, color.opacity(0.08)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
    
    var body: some View {
        Button(action: {
            AppTheme.Haptics.light()
            action()
        }) {
            HStack(spacing: AppTheme.Spacing.lg) {
                ZStack {
                    RoundedRectangle(cornerRadius: AppTheme.CornerRadius.large)
                        .fill(color.opacity(0.25))
                        .frame(width: DeviceLayout.scaled(DeviceLayout.isPad ? 72 : 56), height: DeviceLayout.scaled(DeviceLayout.isPad ? 72 : 56))
                    
                    Image(systemName: icon)
                        .font(AppTheme.Typography.font(size: (DeviceLayout.isPad ? 34 : 26) * AppTheme.Icons.scale, weight: .semibold))
                        .foregroundColor(color)
                }
                
                VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                    Text(title)
                        .font(AppTheme.Typography.heading(DeviceLayout.isPad ? 22 : 18))
                        .foregroundColor(AppTheme.Colors.textPrimary)
                        .minimumScaleFactor(0.75)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                    
                    Text(subtitle)
                        .font(AppTheme.Typography.caption(DeviceLayout.isPad ? 14 : 12))
                        .foregroundColor(AppTheme.Colors.textSecondary)
                        .minimumScaleFactor(0.8)
                        .lineLimit(2)
                    
                    Text(ctaText)
                        .font(AppTheme.Typography.font(size: DeviceLayout.isPad ? 14 : 13, weight: .semibold))
                        .foregroundColor(color)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                Image(systemName: "chevron.right")
                    .font(AppTheme.Typography.font(size: 16 * AppTheme.Icons.scale, weight: .semibold))
                    .foregroundColor(AppTheme.Colors.textSecondary)
            }
            .padding(DeviceLayout.isPad ? AppTheme.Spacing.xl : AppTheme.Spacing.lg)
            .frame(maxWidth: .infinity, minHeight: DeviceLayout.isPad ? 200 : 150)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.large)
                    .fill(backgroundGradient)
            )
            .cardBorder(cornerRadius: AppTheme.CornerRadius.large)
            .shadow(
                color: AppTheme.Shadows.medium.color,
                radius: AppTheme.Shadows.medium.radius,
                x: AppTheme.Shadows.medium.x,
                y: AppTheme.Shadows.medium.y
            )
        }
        .buttonStyle(ScaleButtonStyle())
        .accessibilityLabel(title)
        .accessibilityHint(subtitle)
    }
}

// MARK: - Feedback Plain Button Style / Scale Button Style (shared implementation)
struct FeedbackPlainButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(AppTheme.Animation.quick, value: configuration.isPressed)
    }
}

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(AppTheme.Animation.quick, value: configuration.isPressed)
    }
}

// MARK: - Syllable Chip
struct SyllableChip: View {
    let syllable: String
    let color: Color
    var isHighlighted: Bool = false
    var onTap: (() -> Void)? = nil
    
    @State private var scale: CGFloat = 1.0
    
    var body: some View {
        Text(syllable)
            .font(AppTheme.Typography.syllable())
            .tracking(AppTheme.Spacing.letterSpacingLarge)
            .foregroundColor(AppTheme.Colors.textPrimary)
            .padding(.horizontal, AppTheme.Spacing.md)
            .padding(.vertical, AppTheme.Spacing.sm)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium)
                    .fill(color.opacity(isHighlighted ? 1.0 : 0.6))
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium)
                    .stroke(color, lineWidth: isHighlighted ? 3 : 0)
            )
            .scaleEffect(scale)
            .onTapGesture {
                guard let onTap else { return }
                AppTheme.Haptics.light()
                withAnimation(AppTheme.Animation.bouncy) { scale = 1.15 }
                Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(150))
                    withAnimation(AppTheme.Animation.bouncy) { scale = 1.0 }
                }
                onTap()
            }
            .accessibilityLabel("Syllable: \(syllable)")
            .accessibilityHint("Tap to hear pronunciation")
    }
}

// MARK: - Icon Button
struct IconButton: View {
    let icon: String
    var size: CGFloat = 24
    var backgroundColor: Color = AppTheme.Colors.primary
    var iconColor: Color = .white
    var action: () -> Void
    
    var body: some View {
        Button(action: {
            AppTheme.Haptics.light()
            action()
        }) {
            let iconSize = size * AppTheme.Icons.scale
            Image(systemName: icon)
                .font(AppTheme.Typography.font(size: iconSize, weight: .semibold))
                .foregroundColor(iconColor)
                .frame(width: DeviceLayout.scaled(iconSize * 2.2), height: DeviceLayout.scaled(iconSize * 2.2))
                .background(
                    Circle()
                        .fill(backgroundColor)
                )
                .shadow(
                    color: backgroundColor.opacity(0.3),
                    radius: 4,
                    x: 0,
                    y: 2
                )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Progress Ring
struct ProgressRing: View {
    let progress: Double
    var lineWidth: CGFloat = DeviceLayout.scaled(8)
    var size: CGFloat = DeviceLayout.scaled(60)
    var backgroundColor: Color = AppTheme.Colors.secondaryBackground
    var foregroundColor: Color = AppTheme.Colors.primary
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(backgroundColor, lineWidth: lineWidth)
            
            Circle()
                .trim(from: 0, to: min(progress, 1.0))
                .stroke(
                    foregroundColor,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(AppTheme.Animation.smooth, value: progress)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Streak Indicator
struct StreakIndicator: View {
    let streak: Int
    
    var body: some View {
        HStack(spacing: AppTheme.Spacing.xs) {
            Image(systemName: streak > 0 ? "flame.fill" : "flame")
                .font(AppTheme.Typography.font(size: 24 * AppTheme.Icons.scale, weight: .semibold))
                .foregroundColor(streak > 0 ? AppTheme.Colors.streak : AppTheme.Colors.textMuted)
            
            Text("\(streak)")
                .font(AppTheme.Typography.heading(20))
                .foregroundColor(streak > 0 ? AppTheme.Colors.streak : AppTheme.Colors.textMuted)
        }
        .padding(.horizontal, AppTheme.Spacing.md)
        .padding(.vertical, AppTheme.Spacing.sm)
        .background(
            Capsule()
                .fill(streak > 0 ? AppTheme.Colors.streak.opacity(0.15) : AppTheme.Colors.secondaryBackground)
        )
    }
}

// MARK: - Points Badge
struct PointsBadge: View {
    let points: Int
    var showPlus: Bool = false
    
    var body: some View {
        HStack(spacing: AppTheme.Spacing.xs) {
            Image(systemName: "star.fill")
                .font(AppTheme.Typography.font(size: 20 * AppTheme.Icons.scale, weight: .semibold))
                .foregroundColor(AppTheme.Colors.gold)
            
            Text(showPlus ? "+\(points)" : "\(points)")
                .font(AppTheme.Typography.body())
                .foregroundColor(AppTheme.Colors.textPrimary)
        }
        .padding(.horizontal, AppTheme.Spacing.md)
        .padding(.vertical, AppTheme.Spacing.sm)
        .background(
            Capsule()
                .fill(AppTheme.Colors.gold.opacity(0.15))
        )
    }
}

// MARK: - Success Checkmark
struct SuccessCheckmark: View {
    @State private var isAnimating = false
    
    var body: some View {
        ZStack {
            Circle()
                .fill(AppTheme.Colors.success)
                .frame(width: DeviceLayout.scaled(80), height: DeviceLayout.scaled(80))
                .scaleEffect(isAnimating ? 1.0 : 0.5)
                .opacity(isAnimating ? 1.0 : 0.0)
            
            Image(systemName: "checkmark")
                .font(AppTheme.Typography.font(size: 40, weight: .bold))
                .foregroundColor(.white)
                .scaleEffect(isAnimating ? 1.0 : 0.3)
                .opacity(isAnimating ? 1.0 : 0.0)
        }
        .onAppear {
            withAnimation(AppTheme.Animation.bouncy) {
                isAnimating = true
            }
        }
    }
}

// MARK: - Confetti View
struct ConfettiView: View {
    @State private var confettiPieces: [ConfettiPiece] = []
    
    private var colors: [Color] {
        let syllableColors = AppTheme.Colors.syllableColors
        return [
            AppTheme.Colors.accent,
            AppTheme.Colors.primary,
            AppTheme.Colors.success,
            syllableColors.first ?? AppTheme.Colors.accent,
            syllableColors.dropFirst().first ?? AppTheme.Colors.primary,
            AppTheme.Colors.gold
        ]
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(confettiPieces) { piece in
                    ConfettiPieceView(piece: piece)
                }
            }
            .onAppear {
                createConfetti(in: geometry.size)
            }
        }
        .allowsHitTesting(false)
    }
    
    private func createConfetti(in size: CGSize) {
        let w = max(1, size.width)
        confettiPieces = (0..<50).map { i in
            ConfettiPiece(
                id: i,
                color: colors.randomElement() ?? .yellow,
                x: CGFloat.random(in: 0...w),
                y: -20,
                rotation: Double.random(in: 0...360),
                scale: CGFloat.random(in: 0.5...1.2)
            )
        }
    }
}

struct ConfettiPiece: Identifiable {
    let id: Int
    let color: Color
    let x: CGFloat
    let y: CGFloat
    let rotation: Double
    let scale: CGFloat
}

struct ConfettiPieceView: View {
    let piece: ConfettiPiece
    @State private var offsetY: CGFloat = 0
    @State private var rotation: Double = 0
    @State private var opacity: Double = 1
    
    var body: some View {
        Rectangle()
            .fill(piece.color)
            .frame(width: 10 * piece.scale, height: 10 * piece.scale)
            .rotationEffect(.degrees(rotation))
            .position(x: piece.x, y: piece.y + offsetY)
            .opacity(opacity)
            .onAppear {
                withAnimation(.easeIn(duration: Double.random(in: 2...3))) {
                    offsetY = 800
                    rotation = piece.rotation + Double.random(in: 360...720)
                }
                withAnimation(.easeIn(duration: 2.5).delay(1)) {
                    opacity = 0
                }
            }
    }
}

// MARK: - Loading Dots
struct LoadingDots: View {
    @State private var animating = false
    
    var body: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            ForEach(0..<3) { index in
                Circle()
                    .fill(AppTheme.Colors.primary)
                    .frame(width: DeviceLayout.scaled(12), height: DeviceLayout.scaled(12))
                    .scaleEffect(animating ? 1.2 : 0.8)
                    .animation(
                        AppTheme.Animation.smooth
                            .repeatForever(autoreverses: true)
                            .delay(Double(index) * 0.2),
                        value: animating
                    )
            }
        }
        .onAppear {
            animating = true
        }
    }
}

// MARK: - Difficulty Badge
struct DifficultyBadge: View {
    enum Level: String {
        case easy = "Easy"
        case medium = "Medium"
        case hard = "Hard"
    }
    
    let level: Level
    @ObservedObject var themeManager = ThemeManager.shared
    
    private var levelColor: Color {
        switch level {
        case .easy: return themeManager.colors.success
        case .medium: return themeManager.colors.warning
        case .hard: return themeManager.colors.accent
        }
    }
    
    var body: some View {
        Text(level.rawValue)
            .font(AppTheme.Typography.font(size: 13, weight: .semibold))
            .foregroundColor(levelColor)
            .lineLimit(1)
            .fixedSize(horizontal: true, vertical: false)
            .padding(.horizontal, AppTheme.Spacing.sm)
            .padding(.vertical, AppTheme.Spacing.xs)
            .background(
                Capsule()
                    .fill(levelColor.opacity(0.2))
            )
    }
}

// MARK: - Empty State View
struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    var buttonTitle: String? = nil
    var buttonAction: (() -> Void)? = nil
    
    var body: some View {
        VStack(spacing: AppTheme.Spacing.lg) {
            Image(systemName: icon)
                .font(AppTheme.Typography.font(size: 60, weight: .light))
                .foregroundColor(AppTheme.Colors.textMuted)
            
            VStack(spacing: AppTheme.Spacing.sm) {
                Text(title)
                    .font(AppTheme.Typography.heading())
                    .foregroundColor(AppTheme.Colors.textPrimary)
                
                Text(message)
                    .font(AppTheme.Typography.body())
                    .foregroundColor(AppTheme.Colors.textSecondary)
                    .multilineTextAlignment(.center)
            }
            
            if let buttonTitle = buttonTitle, let action = buttonAction {
                Button(action: action) {
                    Text(buttonTitle)
                }
                .buttonStyle(PrimaryButtonStyle())
            }
        }
        .padding(AppTheme.Spacing.xl)
    }
}

// MARK: - Floating Points Animation
struct FloatingPoints: View {
    let points: Int
    @State private var offsetY: CGFloat = 0
    @State private var opacity: Double = 1
    
    var body: some View {
        Text("+\(points)")
            .font(AppTheme.Typography.heading(28))
            .foregroundColor(AppTheme.Colors.gold)
            .offset(y: offsetY)
            .opacity(opacity)
            .onAppear {
                withAnimation(.easeOut(duration: 1.5)) {
                    offsetY = -80
                }
                withAnimation(.easeIn(duration: 1.0).delay(0.5)) {
                    opacity = 0
                }
            }
    }
}

// MARK: - Attempt Indicator
struct AttemptIndicator: View {
    let currentAttempt: Int
    let maxAttempts: Int
    
    var body: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            ForEach(0..<maxAttempts, id: \.self) { index in
                Circle()
                    .fill(index < currentAttempt ? AppTheme.Colors.accent : AppTheme.Colors.secondaryBackground)
                    .frame(width: DeviceLayout.scaled(12), height: DeviceLayout.scaled(12))
                    .animation(AppTheme.Animation.standard, value: currentAttempt)
            }
        }
    }
}

// MARK: - Word Card
struct WordCard: View {
    let word: String
    var isSelected: Bool = false
    var onTap: () -> Void
    
    var body: some View {
        Button(action: {
            AppTheme.Haptics.light()
            onTap()
        }) {
            Text(word)
                .font(AppTheme.Typography.body(20))
                .tracking(AppTheme.Spacing.letterSpacingMedium)
                .foregroundColor(isSelected ? .white : AppTheme.Colors.textPrimary)
                .padding(.horizontal, AppTheme.Spacing.md)
                .padding(.vertical, AppTheme.Spacing.sm)
                .background(
                    RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium)
                        .fill(isSelected ? AppTheme.Colors.primary : AppTheme.Colors.cardBackground)
                )
                .cardBorder(cornerRadius: AppTheme.CornerRadius.medium)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Close Button
struct CloseButton: View {
    var action: () -> Void
    
    var body: some View {
        Button(action: {
            AppTheme.Haptics.light()
            action()
        }) {
            Image(systemName: "xmark")
                .font(AppTheme.Typography.font(size: 18 * AppTheme.Icons.scale, weight: .bold))
                .foregroundColor(AppTheme.Colors.textSecondary)
                .frame(width: DeviceLayout.scaled(40), height: DeviceLayout.scaled(40))
                .background(
                    Circle()
                        .fill(AppTheme.Colors.secondaryBackground)
                )
        }
    }
}
