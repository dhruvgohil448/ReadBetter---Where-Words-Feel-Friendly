import SwiftUI

// MARK: - Home View
struct HomeView: View {
    var onNavigateToScreen: ((ContentView.Destination, Word?) -> Void)? = nil
    
    @StateObject private var progress = UserProgress.shared
    @ObservedObject private var themeManager = ThemeManager.shared
    @ObservedObject private var dyslexiaManager = DyslexiaManager.shared
    
    @State private var animateCards = false
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    var body: some View {
        NavigationStack {
            ZStack {
                ThemedBackground(showDecorations: true)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: AppTheme.Spacing.xl) {
                        welcomeHeader
                        wordOfTheDayCard
                        primaryActionsSection
                        statsRow
                        tipsSection
                    }
                    .padding(.horizontal, AppTheme.Spacing.contentHorizontal)
                    .padding(.bottom, AppTheme.Spacing.xxl)
                }
                .scrollContentBackground(.hidden)
            }
            .toolbar(.hidden, for: .navigationBar)
            .onAppear {
                if !animateCards {
                    withAnimation(reduceMotion ? nil : AppTheme.Animation.standard.delay(0.2)) {
                        animateCards = true
                    }
                }
            }
        }
    }
    
    /// Min height for greeting + title block so layout doesn’t shift when toggling dyslexia (always reserve space for 2-line title).
    private var welcomeTitleBlockMinHeight: CGFloat {
        let greetingLine: CGFloat = 26
        let titleTwoLines: CGFloat = 54
        return greetingLine + AppTheme.Spacing.xs + titleTwoLines
    }
    
    // MARK: - Welcome Header
    private var welcomeHeader: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            // Row 1: Greeting + title (fixed-height block so dyslexia toggle doesn’t move content)
            VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                Text(greeting)
                    .font(AppTheme.Typography.body(dyslexiaManager.isEnabled ? 22 : 20))
                    .foregroundColor(themeManager.colors.textSecondary)
                    .lineLimit(1)
                
                Text("Ready to Read!")
                    .font(AppTheme.Typography.title(dyslexiaManager.isEnabled ? 34 : 40))
                    .foregroundColor(themeManager.colors.textPrimary)
                    .lineLimit(2)
                    .minimumScaleFactor(dyslexiaManager.isEnabled ? 0.75 : 0.85)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(minHeight: welcomeTitleBlockMinHeight)
            .frame(maxWidth: .infinity, alignment: .leading)
            
            // Row 2: Streak left; dyslexia toggle + theme grouped on the right
            HStack(spacing: DeviceLayout.isPad ? AppTheme.Spacing.md : AppTheme.Spacing.sm) {
                Button(action: {
                    AppTheme.Haptics.light()
                    onNavigateToScreen?(.progress, nil)
                }) {
                    StreakIndicator(streak: progress.currentStreak)
                }
                .buttonStyle(FeedbackPlainButtonStyle())
                .accessibilityLabel("View progress")
                
                Spacer(minLength: AppTheme.Spacing.sm)
                
                HStack(spacing: AppTheme.Spacing.sm) {
                    DyslexiaToggleButton()
                    Button(action: {
                        AppTheme.Haptics.light()
                        cycleTheme()
                    }) {
                        Image(systemName: "paintpalette.fill")
                            .font(AppTheme.Typography.font(size: 24 * AppTheme.Icons.scale, weight: .medium))
                            .foregroundColor(themeManager.colors.textSecondary)
                            .padding(DeviceLayout.isPad ? AppTheme.Spacing.sm : AppTheme.Spacing.xs)
                            .background(
                                Circle()
                                    .fill(themeManager.colors.cardBackground.opacity(0.8))
                            )
                            .frame(minWidth: DeviceLayout.scaled(44), minHeight: DeviceLayout.scaled(44))
                    }
                    .accessibilityLabel("Change theme")
                }
            }
        }
        .padding(.top, DeviceLayout.isPad ? AppTheme.Spacing.lg : AppTheme.Spacing.md)
    }
    
    // MARK: - Stats Row
    private var statsRow: some View {
        let navigateToProgress = {
            AppTheme.Haptics.light()
            onNavigateToScreen?(.progress, nil)
        }
        return HStack(spacing: AppTheme.Spacing.md) {
            MiniStatCard(
                value: "\(progress.totalPoints)",
                label: "Points",
                icon: "star.fill",
                color: AppTheme.Colors.gold,
                action: navigateToProgress
            )
            
            MiniStatCard(
                value: "\(progress.wordsRead)",
                label: "Words",
                icon: "text.word.spacing",
                color: AppTheme.Colors.primary,
                action: navigateToProgress
            )
            
            MiniStatCard(
                value: "\(progress.unlockedBadges.count)",
                label: "Badges",
                icon: "medal.fill",
                color: AppTheme.Colors.accent,
                action: navigateToProgress
            )
        }
    }
    
    // MARK: - Word of the Day Card
    private var wordOfTheDayCard: some View {
        let word = WordData.wordOfTheDay
        let navigateToPractice = {
            AppTheme.Haptics.medium()
            onNavigateToScreen?(.practice, word)
        }
        
        return VStack(spacing: AppTheme.Spacing.md) {
            HStack {
                VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                    HStack(spacing: AppTheme.Spacing.xs) {
                        Image(systemName: "sparkles")
                            .foregroundColor(AppTheme.Colors.gold)
                        Text("Word of the Day")
                            .font(AppTheme.Typography.caption())
                            .foregroundColor(AppTheme.Colors.textSecondary)
                    }
                    
                    Text(word.text)
                        .font(AppTheme.Typography.heading(28))
                        .tracking(AppTheme.Spacing.letterSpacingMedium)
                        .foregroundColor(AppTheme.Colors.textPrimary)
                        .minimumScaleFactor(0.7)
                        .lineLimit(1)
                    
                    // Syllables
                    HStack(spacing: AppTheme.Spacing.xs) {
                        ForEach(Array(word.syllables.enumerated()), id: \.offset) { index, syllable in
                            Text(syllable)
                                .font(AppTheme.Typography.caption())
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(AppTheme.Colors.syllableColors[index % AppTheme.Colors.syllableColors.count].opacity(0.3))
                                )
                        }
                    }
                }
                
                Spacer()
                
                // Play button (consumes tap so it doesn't trigger card navigation)
                IconButton(
                    icon: "speaker.wave.2.fill",
                    size: 24,
                    backgroundColor: AppTheme.Colors.primary
                ) {
                    SpeechService.shared.speak(word.text, rate: 0.4)
                }
            }
            
            Button(action: navigateToPractice) {
                Text("Practice Now")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(AccentButtonStyle())
        }
        .contentShape(Rectangle())
        .onTapGesture {
            navigateToPractice()
        }
        .padding(AppTheme.Spacing.lg)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.CornerRadius.large)
                .fill(
                    LinearGradient(
                        colors: [AppTheme.Colors.cardBackground, AppTheme.Colors.secondaryBackground],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .cardBorder(cornerRadius: AppTheme.CornerRadius.large)
        .shadow(
            color: AppTheme.Shadows.medium.color,
            radius: AppTheme.Shadows.medium.radius,
            x: AppTheme.Shadows.medium.x,
            y: AppTheme.Shadows.medium.y
        )
        .opacity(animateCards ? 1 : 0)
        .offset(y: animateCards ? 0 : 20)
    }
    
    // MARK: - Primary Actions Section (Word Practice + Scan & Learn)
    private var primaryActionsSection: some View {
        Group {
            if DeviceLayout.isPad {
                HStack(alignment: .top, spacing: AppTheme.Spacing.lg) {
                    primaryActionWordPractice
                    primaryActionScanLearn
                }
            } else {
                VStack(spacing: AppTheme.Spacing.lg) {
                    primaryActionWordPractice
                    primaryActionScanLearn
                }
            }
        }
        .opacity(animateCards ? 1 : 0)
        .offset(y: animateCards ? 0 : 20)
    }
    
    private var primaryActionWordPractice: some View {
        PrimaryActionCard(
            icon: "text.book.closed.fill",
            title: "Word Practice",
            subtitle: "Learn words with syllables",
            ctaText: "Start practicing",
            color: AppTheme.Colors.primary,
            gradientColors: [AppTheme.Colors.cardBackground, AppTheme.Colors.secondaryBackground]
        ) {
            onNavigateToScreen?(.practice, nil)
        }
    }
    
    private var primaryActionScanLearn: some View {
        PrimaryActionCard(
            icon: "viewfinder",
            title: "Scan & Learn",
            subtitle: "Practice words from books",
            ctaText: "Scan a page",
            color: AppTheme.Colors.success,
            gradientColors: [AppTheme.Colors.cardBackground, AppTheme.Colors.secondaryBackground]
        ) {
            onNavigateToScreen?(.scan, nil)
        }
    }
    
    // MARK: - Tips Section
    private var tipsSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xl) {
            Text("Reading Tips")
                .font(AppTheme.Typography.heading(18))
                .foregroundColor(themeManager.colors.textPrimary)
            
            VStack(spacing: AppTheme.Spacing.sm) {
                TipRow(icon: "hand.tap", text: "Tap words to split into syllables")
                TipRow(icon: "speaker.wave.2", text: "Listen to pronunciation before trying")
                TipRow(icon: "tortoise", text: "Use slow mode for difficult words")
                TipRow(icon: "flame", text: "Build your streak for bonus points")
            }
            .padding(AppTheme.Spacing.md)
            .background(themeManager.colors.cardBackground.opacity(0.9))
            .cornerRadius(AppTheme.CornerRadius.large)
            .cardBorder(cornerRadius: AppTheme.CornerRadius.large)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, DeviceLayout.isPad ? AppTheme.Spacing.lg : 0)
        .id(dyslexiaManager.isEnabled)
        .opacity(animateCards ? 1 : 0)
    }
    
    // MARK: - Theme
    private func cycleTheme() {
        let all = AppThemeType.allCases
        guard let idx = all.firstIndex(of: themeManager.currentTheme) else { return }
        let nextIdx = (idx + 1) % all.count
        themeManager.setTheme(all[nextIdx])
    }
    
    // MARK: - Greeting
    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12:
            return "Good morning"
        case 12..<17:
            return "Good afternoon"
        case 17..<21:
            return "Good evening"
        default:
            return "Hello"
        }
    }
}

// MARK: - Mini Stat Card
struct MiniStatCard: View {
    let value: String
    let label: String
    let icon: String
    let color: Color
    var action: (() -> Void)? = nil
    
    @ObservedObject var themeManager = ThemeManager.shared
    
    var body: some View {
        let content = VStack(spacing: AppTheme.Spacing.xs) {
            Image(systemName: icon)
                .font(AppTheme.Typography.font(size: 22 * AppTheme.Icons.scale, weight: .regular))
                .foregroundColor(color)
            
            Text(value)
                .font(AppTheme.Typography.heading(24))
                .foregroundColor(themeManager.colors.textPrimary)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
            
            Text(label)
                .font(AppTheme.Typography.caption(14))
                .foregroundColor(themeManager.colors.textSecondary)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(AppTheme.Spacing.sm)
        .background(themeManager.colors.cardBackground.opacity(0.9))
        .cornerRadius(AppTheme.CornerRadius.medium)
        .cardBorder(cornerRadius: AppTheme.CornerRadius.medium)
        .shadow(
            color: AppTheme.Shadows.small.color,
            radius: AppTheme.Shadows.small.radius,
            x: AppTheme.Shadows.small.x,
            y: AppTheme.Shadows.small.y
        )
        
        if let action = action {
            Button(action: action) {
                content
            }
            .buttonStyle(FeedbackPlainButtonStyle())
        } else {
            content
        }
    }
}

// MARK: - Tip Row
struct TipRow: View {
    let icon: String
    let text: String
    
    @ObservedObject var themeManager = ThemeManager.shared
    @ObservedObject private var dyslexiaManager = DyslexiaManager.shared
    
    var body: some View {
        HStack(spacing: AppTheme.Spacing.md) {
            Image(systemName: icon)
                .font(AppTheme.Typography.font(size: 16, weight: .regular))
                .foregroundColor(themeManager.colors.primary)
                .frame(width: 24)
            
            Text(text)
                .font(AppTheme.Typography.caption())
                .foregroundColor(themeManager.colors.textSecondary)
                .minimumScaleFactor(0.8)
            
            Spacer()
        }
    }
}

// MARK: - Preview
#Preview {
    HomeView(onNavigateToScreen: nil)
}
