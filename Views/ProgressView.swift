import SwiftUI

// MARK: - Progress View
struct ProgressView: View {
    var showBackButton: Bool = false
    var onBack: (() -> Void)? = nil
    
    @StateObject private var progress = UserProgress.shared
    
    @State private var selectedBadge: Badge?
    
    @ObservedObject private var themeManager = ThemeManager.shared
    @ObservedObject private var layoutMetrics = LayoutMetrics.shared
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    private var statsGridColumns: [GridItem] {
        let width = layoutMetrics.effectiveContentWidth
        let count = width < 500 ? 2 : 4
        return Array(repeating: GridItem(.flexible()), count: count)
    }
    
    private var badgesGridColumns: [GridItem] {
        let width = layoutMetrics.effectiveContentWidth
        let count = width < 500 ? 2 : (width < 700 ? 3 : 4)
        return Array(repeating: GridItem(.flexible()), count: count)
    }
    
    var body: some View {
        ZStack {
            if !showBackButton {
                ThemedBackground(showDecorations: true)
                    .ignoresSafeArea()
            }
            
            ScrollView {
                VStack(spacing: AppTheme.Spacing.xl) {
                // Header stats
                statsHeader
                
                // Streak section
                streakSection
                
                // Badges section
                badgesSection
                }
                .padding(.horizontal, AppTheme.Spacing.contentHorizontal)
                .padding(.vertical, AppTheme.Spacing.md)
            }
            .scrollContentBackground(.hidden)
        }
        .overlay(alignment: .topLeading) {
            if showBackButton {
                GlassBackButton {
                    if let onBack = onBack {
                        onBack()
                    } else {
                        dismiss()
                    }
                }
                .padding(.top, DeviceLayout.isPad ? AppTheme.Spacing.md : AppTheme.Spacing.sm)
                .padding(.leading, AppTheme.Spacing.md)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .overlay {
            if let badge = selectedBadge {
                BadgePopupView(badge: badge) {
                    withAnimation(reduceMotion ? nil : AppTheme.Animation.standard) {
                        selectedBadge = nil
                    }
                }
                .transition(.scale(scale: 0.9).combined(with: .opacity))
            }
        }
        .animation(reduceMotion ? nil : AppTheme.Animation.standard, value: selectedBadge != nil)
    }
    
    // MARK: - Stats Header
    private var statsHeader: some View {
        VStack(spacing: AppTheme.Spacing.lg) {
            Text("Your Progress")
                .font(AppTheme.Typography.title())
                .foregroundColor(AppTheme.Colors.textPrimary)
            
            // Main stats grid (adaptive columns)
            LazyVGrid(columns: statsGridColumns, spacing: AppTheme.Spacing.md) {
                StatCard(
                    icon: "star.fill",
                    value: "\(progress.totalPoints)",
                    label: "Total Points",
                    color: AppTheme.Colors.gold
                )
                
                StatCard(
                    icon: "text.word.spacing",
                    value: "\(progress.wordsRead)",
                    label: "Words Read",
                    color: AppTheme.Colors.primary
                )
                
                StatCard(
                    icon: "mic.fill",
                    value: "\(progress.perfectPronunciations)",
                    label: "Perfect",
                    color: AppTheme.Colors.success
                )
            }
        }
    }
    
    // MARK: - Streak Section
    private var streakSection: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            HStack {
                Text("Reading Streak")
                    .font(AppTheme.Typography.heading(20))
                    .foregroundColor(AppTheme.Colors.textPrimary)
                
                Spacer()
            }
            
            HStack(spacing: AppTheme.Spacing.lg) {
                // Streak display
                VStack(spacing: AppTheme.Spacing.sm) {
                    HStack(spacing: AppTheme.Spacing.sm) {
                        Image(systemName: progress.currentStreak > 0 ? "flame.fill" : "flame")
                            .font(AppTheme.Typography.font(size: 44 * AppTheme.Icons.scale, weight: .semibold))
                            .foregroundColor(progress.currentStreak > 0 ? AppTheme.Colors.streak : AppTheme.Colors.textMuted)
                        
                        Text("\(progress.currentStreak)")
                            .font(AppTheme.Typography.title(48))
                            .foregroundColor(progress.currentStreak > 0 ? AppTheme.Colors.streak : AppTheme.Colors.textMuted)
                    }
                    
                    Text(progress.currentStreak == 1 ? "day" : "days")
                        .font(AppTheme.Typography.body())
                        .foregroundColor(AppTheme.Colors.textSecondary)
                }
                
                Spacer()
                
                // Streak message
                VStack(alignment: .trailing, spacing: AppTheme.Spacing.xs) {
                    Text(streakMessage)
                        .font(AppTheme.Typography.body())
                        .foregroundColor(AppTheme.Colors.textPrimary)
                        .multilineTextAlignment(.trailing)
                    
                    if progress.currentStreak >= 5 {
                        Text("1.5x points bonus active!")
                            .font(AppTheme.Typography.caption())
                            .foregroundColor(AppTheme.Colors.gold)
                    }
                }
            }
            .padding(AppTheme.Spacing.lg)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.large)
                    .fill(progress.currentStreak > 0 ? AppTheme.Colors.streak.opacity(0.1) : AppTheme.Colors.secondaryBackground)
            )
            .cardBorder(cornerRadius: AppTheme.CornerRadius.large)
        }
    }
    
    // MARK: - Badges Section
    private var badgesSection: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            HStack {
                Text("Badges")
                    .font(AppTheme.Typography.heading(20))
                    .foregroundColor(AppTheme.Colors.textPrimary)
                
                Spacer()
                
                Text("\(progress.unlockedBadges.count)/\(Badge.allBadges.count)")
                    .font(AppTheme.Typography.caption())
                    .foregroundColor(AppTheme.Colors.textSecondary)
            }
            
            // Badges grid (adaptive columns)
            LazyVGrid(columns: badgesGridColumns, spacing: AppTheme.Spacing.md) {
                ForEach(progress.badges) { badge in
                    BadgeCard(badge: badge) {
                        selectedBadge = badge
                    }
                }
            }
        }
    }
    
    // MARK: - Streak Message
    private var streakMessage: String {
        switch progress.currentStreak {
        case 0:
            return "Start reading to build your streak!"
        case 1:
            return "Great start! Keep it going!"
        case 2...4:
            return "You're doing amazing!"
        case 5...6:
            return "Incredible! Bonus activated!"
        case 7...13:
            return "One week strong!"
        case 14...29:
            return "Two weeks! Unstoppable!"
        default:
            return "You're a reading champion!"
        }
    }
}

// MARK: - Stat Card
struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: AppTheme.Spacing.sm) {
            Image(systemName: icon)
                .font(AppTheme.Typography.font(size: 26 * AppTheme.Icons.scale, weight: .regular))
                .foregroundColor(color)
            
            Text(value)
                .font(AppTheme.Typography.heading(28))
                .foregroundColor(AppTheme.Colors.textPrimary)
            
            Text(label)
                .font(AppTheme.Typography.caption())
                .foregroundColor(AppTheme.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(AppTheme.Spacing.md)
        .background(AppTheme.Colors.cardBackground)
        .cornerRadius(AppTheme.CornerRadius.large)
        .cardBorder(cornerRadius: AppTheme.CornerRadius.large)
        .shadow(
            color: AppTheme.Shadows.small.color,
            radius: AppTheme.Shadows.small.radius,
            x: AppTheme.Shadows.small.x,
            y: AppTheme.Shadows.small.y
        )
    }
}

// MARK: - Badge Card
struct BadgeCard: View {
    let badge: Badge
    var onTap: () -> Void
    
    var body: some View {
        Button(action: {
            AppTheme.Haptics.light()
            onTap()
        }) {
            VStack(spacing: AppTheme.Spacing.sm) {
                ZStack {
                    Circle()
                        .fill(badge.isUnlocked ? AppTheme.Colors.gold.opacity(0.2) : AppTheme.Colors.secondaryBackground)
                        .frame(width: DeviceLayout.scaled(60), height: DeviceLayout.scaled(60))
                    
                    Image(systemName: badge.icon)
                        .font(AppTheme.Typography.font(size: 26 * AppTheme.Icons.scale, weight: .semibold))
                        .foregroundColor(badge.isUnlocked ? AppTheme.Colors.gold : AppTheme.Colors.textMuted)
                }
                
                Text(badge.name)
                    .font(AppTheme.Typography.caption())
                    .foregroundColor(badge.isUnlocked ? AppTheme.Colors.textPrimary : AppTheme.Colors.textMuted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity)
            .padding(AppTheme.Spacing.sm)
            .background(AppTheme.Colors.cardBackground)
            .cornerRadius(AppTheme.CornerRadius.medium)
            .cardBorder(cornerRadius: AppTheme.CornerRadius.medium)
            .opacity(badge.isUnlocked ? 1.0 : 0.6)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Badge Popup View
struct BadgePopupView: View {
    let badge: Badge
    var onDismiss: () -> Void
    
    @ObservedObject private var themeManager = ThemeManager.shared
    
    private let maxPopupWidth: CGFloat = 760
    private var maxPopupHeight: CGFloat {
        DeviceLayout.isPad ? 720 : 480
    }
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture {
                    onDismiss()
                }
            
            BadgeDetailView(badge: badge, onDismiss: onDismiss)
                .frame(maxWidth: maxPopupWidth, maxHeight: maxPopupHeight)
                .background(themeManager.colors.background)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.CornerRadius.large, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.CornerRadius.large, style: .continuous)
                        .stroke(themeManager.colors.textMuted.opacity(0.2), lineWidth: 1)
                )
                .shadow(
                    color: Color.black.opacity(0.25),
                    radius: 24,
                    x: 0,
                    y: 12
                )
                .padding(AppTheme.Spacing.xl)
        }
    }
}

// MARK: - Badge Detail View
struct BadgeDetailView: View {
    let badge: Badge
    var onDismiss: (() -> Void)? = nil
    
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var themeManager = ThemeManager.shared
    
    private func dismissAction() {
        if let onDismiss {
            onDismiss()
        } else {
            dismiss()
        }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: AppTheme.Spacing.xl) {
                // Badge icon
                ZStack {
                    Circle()
                        .fill(badge.isUnlocked ? themeManager.colors.gold.opacity(0.2) : themeManager.colors.secondaryBackground)
                        .frame(width: DeviceLayout.scaled(100), height: DeviceLayout.scaled(100))
                    
                    Image(systemName: badge.icon)
                        .font(AppTheme.Typography.font(size: 48 * AppTheme.Icons.scale, weight: .semibold))
                        .foregroundColor(badge.isUnlocked ? themeManager.colors.gold : themeManager.colors.textMuted)
                }
                .padding(.top, AppTheme.Spacing.md)
                
                // Badge info
                VStack(spacing: AppTheme.Spacing.sm) {
                    Text(badge.name)
                        .font(AppTheme.Typography.heading(22))
                        .foregroundColor(themeManager.colors.textPrimary)
                        .multilineTextAlignment(.center)
                    
                    Text(badge.description)
                        .font(AppTheme.Typography.body(16))
                        .foregroundColor(themeManager.colors.textSecondary)
                        .multilineTextAlignment(.center)
                }
                
                // Requirement
                HStack(spacing: AppTheme.Spacing.xs) {
                    Image(systemName: badge.isUnlocked ? "checkmark.circle.fill" : "circle")
                        .font(AppTheme.Typography.font(size: 22 * AppTheme.Icons.scale, weight: .medium))
                        .foregroundColor(badge.isUnlocked ? themeManager.colors.success : themeManager.colors.textMuted)
                    
                    Text(badge.requirement.description)
                        .font(AppTheme.Typography.caption(14))
                        .foregroundColor(themeManager.colors.textSecondary)
                }
                .padding(AppTheme.Spacing.md)
                .frame(maxWidth: .infinity)
                .background(themeManager.colors.secondaryBackground)
                .cornerRadius(AppTheme.CornerRadius.medium)
                .cardBorder(cornerRadius: AppTheme.CornerRadius.medium)
                
                if badge.isUnlocked, let date = badge.unlockedDate {
                    Text("Unlocked on \(date.formatted(date: .abbreviated, time: .omitted))")
                        .font(AppTheme.Typography.caption(13))
                        .foregroundColor(themeManager.colors.textMuted)
                }
                
                Button(action: dismissAction) {
                    Text("Done")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.horizontal, AppTheme.Spacing.xl)
                .padding(.top, AppTheme.Spacing.sm)
                .padding(.bottom, AppTheme.Spacing.xl)
            }
            .padding(.horizontal, AppTheme.Spacing.xl)
        }
        .scrollIndicators(.hidden)
        .background(themeManager.colors.background)
    }
}

// MARK: - Badge Unlock Overlay
struct BadgeUnlockOverlay: View {
    let badge: Badge
    var onDismiss: () -> Void
    
    @State private var isAnimating = false
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()
                .onTapGesture {
                    onDismiss()
                }
            
            VStack(spacing: AppTheme.Spacing.xl) {
                // Confetti
                ConfettiView()
                    .frame(height: 200)
                
                Text("Badge Unlocked!")
                    .font(AppTheme.Typography.title())
                    .foregroundColor(.white)
                
                // Badge
                ZStack {
                    Circle()
                        .fill(AppTheme.Colors.gold.opacity(0.3))
                        .frame(width: DeviceLayout.scaled(120), height: DeviceLayout.scaled(120))
                        .scaleEffect(isAnimating ? 1.0 : 0.5)
                    
                    Circle()
                        .fill(AppTheme.Colors.gold.opacity(0.5))
                        .frame(width: DeviceLayout.scaled(100), height: DeviceLayout.scaled(100))
                        .scaleEffect(isAnimating ? 1.0 : 0.5)
                    
                    Image(systemName: badge.icon)
                        .font(AppTheme.Typography.font(size: 48 * AppTheme.Icons.scale, weight: .bold))
                        .foregroundColor(AppTheme.Colors.gold)
                        .scaleEffect(isAnimating ? 1.0 : 0.3)
                }
                
                VStack(spacing: AppTheme.Spacing.sm) {
                    Text(badge.name)
                        .font(AppTheme.Typography.heading())
                        .foregroundColor(.white)
                    
                    Text(badge.description)
                        .font(AppTheme.Typography.body())
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                }
                
                Button(action: {
                    AppTheme.Haptics.light()
                    onDismiss()
                }) {
                    Text("Awesome!")
                        .frame(width: DeviceLayout.scaled(200))
                }
                .buttonStyle(AccentButtonStyle())
            }
            .padding(AppTheme.Spacing.xl)
        }
        .onAppear {
            withAnimation(AppTheme.Animation.bouncy) {
                isAnimating = true
            }
        }
    }
}

// MARK: - Preview
#Preview {
    ProgressView()
}
