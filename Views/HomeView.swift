import SwiftUI

// MARK: - Home View
struct HomeView: View {
    @Binding var selectedTab: ContentView.Tab
    var onNavigateToScreen: ((ContentView.Tab, Word?) -> Void)? = nil
    
    @StateObject private var progress = UserProgress.shared
    @ObservedObject private var themeManager = ThemeManager.shared
    @ObservedObject private var dyslexiaManager = DyslexiaManager.shared
    
    @State private var showSettings = false
    @State private var animateCards = false
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    var body: some View {
        NavigationStack {
            ZStack {
                ThemedBackground(showDecorations: true)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: AppTheme.Spacing.lg) {
                        welcomeHeader
                        statsRow
                        wordOfTheDayCard
                        featuresSection
                        tipsSection
                    }
                    .padding(.horizontal, AppTheme.Spacing.md)
                    .padding(.bottom, AppTheme.Spacing.xxl)
                }
                .scrollContentBackground(.hidden)
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(isPresented: $showSettings) {
                SettingsView()
            }
            .onAppear {
                if !animateCards {
                    withAnimation(reduceMotion ? nil : AppTheme.Animation.standard.delay(0.2)) {
                        animateCards = true
                    }
                }
            }
        }
    }
    
    // MARK: - Welcome Header
    private var welcomeHeader: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            // Row 1: Greeting + title (full width)
            VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                Text(greeting)
                    .font(AppTheme.Typography.body())
                    .foregroundColor(themeManager.colors.textSecondary)
                
                Text("Ready to Read!")
                    .font(AppTheme.Typography.title())
                    .foregroundColor(themeManager.colors.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                    .lineLimit(2)
                    .minimumScaleFactor(0.85)
            }
            
            // Row 2: Buttons
            HStack {
                Button(action: {
                    AppTheme.Haptics.light()
                    if let onNavigate = onNavigateToScreen {
                        onNavigate(.progress, nil)
                    } else {
                        selectedTab = .progress
                    }
                }) {
                    StreakIndicator(streak: progress.currentStreak)
                }
                .buttonStyle(FeedbackPlainButtonStyle())
                .accessibilityLabel("View progress")
                
                Spacer()
                
                DyslexiaToggleButton()
                
                Button(action: {
                    AppTheme.Haptics.light()
                    showSettings = true
                }) {
                    Image(systemName: "gearshape.fill")
                        .font(AppTheme.Typography.font(size: 20, weight: .medium))
                        .foregroundColor(themeManager.colors.textSecondary)
                        .padding(AppTheme.Spacing.sm)
                        .background(
                            Circle()
                                .fill(themeManager.colors.cardBackground.opacity(0.8))
                        )
                }
            }
        }
        .padding(.top, AppTheme.Spacing.md)
    }
    
    // MARK: - Stats Row
    private var statsRow: some View {
        let navigateToProgress = {
            AppTheme.Haptics.light()
            if let onNavigate = onNavigateToScreen {
                onNavigate(.progress, nil)
            } else {
                selectedTab = .progress
            }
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
                .contentShape(Rectangle())
                .onTapGesture {
                    AppTheme.Haptics.medium()
                    if let onNavigate = onNavigateToScreen {
                        onNavigate(.practice, word)
                    } else {
                        selectedTab = .practice
                    }
                }
                
                Spacer()
                
                // Play button
                IconButton(
                    icon: "speaker.wave.2.fill",
                    size: 24,
                    backgroundColor: AppTheme.Colors.primary
                ) {
                    SpeechService.shared.speak(word.text, rate: 0.4)
                }
            }
            
            Button(action: {
                AppTheme.Haptics.medium()
                if let onNavigate = onNavigateToScreen {
                    onNavigate(.practice, word)
                } else {
                    selectedTab = .practice
                }
            }) {
                Text("Practice Now")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(AccentButtonStyle())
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
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.CornerRadius.large)
                .stroke(AppTheme.Colors.gold.opacity(0.3), lineWidth: 1)
        )
        .shadow(
            color: AppTheme.Shadows.medium.color,
            radius: AppTheme.Shadows.medium.radius,
            x: AppTheme.Shadows.medium.x,
            y: AppTheme.Shadows.medium.y
        )
        .opacity(animateCards ? 1 : 0)
        .offset(y: animateCards ? 0 : 20)
    }
    
    // MARK: - Features Section
    private var featuresSection: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            FeatureCard(
                icon: "textformat.abc",
                title: "Word Practice",
                subtitle: "Learn words with syllables",
                color: AppTheme.Colors.primary
            ) {
                if let onNavigate = onNavigateToScreen {
                    onNavigate(.practice, nil)
                } else {
                    selectedTab = .practice
                }
            }
            .opacity(animateCards ? 1 : 0)
            .offset(y: animateCards ? 0 : 20)
            
            FeatureCard(
                icon: "book.fill",
                title: "Stories",
                subtitle: "Read interactive stories",
                color: AppTheme.Colors.accent
            ) {
                if let onNavigate = onNavigateToScreen {
                    onNavigate(.stories, nil)
                } else {
                    selectedTab = .stories
                }
            }
            .opacity(animateCards ? 1 : 0)
            .offset(y: animateCards ? 0 : 20)
            
            FeatureCard(
                icon: "camera.fill",
                title: "Scan & Learn",
                subtitle: "Practice words from books",
                color: AppTheme.Colors.success
            ) {
                if let onNavigate = onNavigateToScreen {
                    onNavigate(.scan, nil)
                } else {
                    selectedTab = .scan
                }
            }
            .opacity(animateCards ? 1 : 0)
            .offset(y: animateCards ? 0 : 20)
            
            FeatureCard(
                icon: "chart.bar.fill",
                title: "My Progress",
                subtitle: "View badges and stats",
                color: AppTheme.Colors.warning
            ) {
                if let onNavigate = onNavigateToScreen {
                    onNavigate(.progress, nil)
                } else {
                    selectedTab = .progress
                }
            }
            .opacity(animateCards ? 1 : 0)
            .offset(y: animateCards ? 0 : 20)
        }
    }
    
    // MARK: - Tips Section
    private var tipsSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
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
        }
        .id(dyslexiaManager.isEnabled)
        .opacity(animateCards ? 1 : 0)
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
                .font(AppTheme.Typography.font(size: 16, weight: .regular))
                .foregroundColor(color)
            
            Text(value)
                .font(AppTheme.Typography.heading(18))
                .foregroundColor(themeManager.colors.textPrimary)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
            
            Text(label)
                .font(AppTheme.Typography.caption(11))
                .foregroundColor(themeManager.colors.textSecondary)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(AppTheme.Spacing.sm)
        .background(themeManager.colors.cardBackground.opacity(0.9))
        .cornerRadius(AppTheme.CornerRadius.medium)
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
    HomeView(selectedTab: .constant(.home))
}
