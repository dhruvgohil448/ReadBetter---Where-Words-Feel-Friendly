import SwiftUI

// MARK: - Onboarding View
struct OnboardingView: View {
    @Binding var hasCompletedOnboarding: Bool
    
    @State private var currentPage = 0
    @State private var animateContent = false
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    private let pages: [OnboardingPage] = [
        OnboardingPage(
            title: "Welcome to ReadBetter",
            subtitle: "Reading made friendly, one syllable at a time",
            icon: "book.fill",
            color: AppTheme.Colors.primary,
            features: [
                "Dyslexia-friendly text display",
                "Tap words to see syllables",
                "Gentle, encouraging feedback"
            ]
        ),
        OnboardingPage(
            title: "Practice Pronunciation",
            subtitle: "Speak confidently with guided practice",
            icon: "mic.fill",
            color: AppTheme.Colors.accent,
            features: [
                "Speech recognition",
                "Multiple attempts to learn",
                "Slow pronunciation mode"
            ]
        ),
        OnboardingPage(
            title: "Read Interactive Stories",
            subtitle: "Explore words through engaging tales",
            icon: "text.book.closed.fill",
            color: AppTheme.Colors.success,
            features: [
                "Tap any word to practice",
                "Progress at your own pace",
                "Beautiful, calm stories"
            ]
        ),
        OnboardingPage(
            title: "Scan Real Books",
            subtitle: "Practice words from any page",
            icon: "camera.fill",
            color: AppTheme.Colors.warning,
            features: [
                "Point camera at text",
                "Instant word detection",
                "Practice anywhere"
            ]
        ),
        OnboardingPage(
            title: "Track Your Progress",
            subtitle: "Earn points and unlock badges",
            icon: "star.fill",
            color: AppTheme.Colors.gold,
            features: [
                "Daily reading streaks",
                "Achievement badges",
                "Points and rewards"
            ]
        )
    ]
    
    var body: some View {
        ZStack {
            ThemedBackground(showDecorations: true)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Page content
                TabView(selection: $currentPage) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                        pageView(page)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(reduceMotion ? nil : AppTheme.Animation.standard, value: currentPage)
                
                // Page indicator and buttons
                bottomSection
            }
        }
        .onAppear {
            withAnimation(reduceMotion ? nil : AppTheme.Animation.standard.delay(0.3)) {
                animateContent = true
            }
        }
    }
    
    // MARK: - Page View
    private func pageView(_ page: OnboardingPage) -> some View {
        VStack(spacing: AppTheme.Spacing.xl) {
            Spacer()
            
            // Icon - scaled for iPad
            ZStack {
                Circle()
                    .fill(page.color.opacity(0.15))
                    .frame(width: DeviceLayout.scaled(160), height: DeviceLayout.scaled(160))
                
                Circle()
                    .fill(page.color.opacity(0.25))
                    .frame(width: DeviceLayout.scaled(120), height: DeviceLayout.scaled(120))
                
                Image(systemName: page.icon)
                    .font(AppTheme.Typography.font(size: 50, weight: .semibold))
                    .foregroundColor(page.color)
            }
            .scaleEffect(animateContent ? 1 : 0.8)
            .opacity(animateContent ? 1 : 0)
            
            // Title and subtitle
            VStack(spacing: AppTheme.Spacing.sm) {
                Text(page.title)
                    .font(AppTheme.Typography.title(28))
                    .foregroundColor(AppTheme.Colors.textPrimary)
                    .multilineTextAlignment(.center)
                
                Text(page.subtitle)
                    .font(AppTheme.Typography.body())
                    .foregroundColor(AppTheme.Colors.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, AppTheme.Spacing.xl)
            
            // Features
            VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                ForEach(page.features, id: \.self) { feature in
                    HStack(spacing: AppTheme.Spacing.md) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(page.color)
                        
                        Text(feature)
                            .font(AppTheme.Typography.body())
                            .foregroundColor(AppTheme.Colors.textPrimary)
                    }
                }
            }
            .padding(AppTheme.Spacing.lg)
            .background(AppTheme.Colors.cardBackground)
            .cornerRadius(AppTheme.CornerRadius.large)
            .cardBorder(cornerRadius: AppTheme.CornerRadius.large)
            .padding(.horizontal, AppTheme.Spacing.xl)
            
            Spacer()
            Spacer()
        }
    }
    
    // MARK: - Bottom Section
    private var bottomSection: some View {
        VStack(spacing: AppTheme.Spacing.lg) {
            // Page indicator - scaled for iPad
            HStack(spacing: AppTheme.Spacing.sm) {
                ForEach(0..<pages.count, id: \.self) { index in
                    Circle()
                        .fill(index == currentPage ? pages[currentPage].color : AppTheme.Colors.textMuted.opacity(0.3))
                        .frame(width: DeviceLayout.scaled(index == currentPage ? 10 : 8), height: DeviceLayout.scaled(index == currentPage ? 10 : 8))
                        .animation(reduceMotion ? nil : AppTheme.Animation.quick, value: currentPage)
                }
            }
            
            // Buttons
            HStack(spacing: AppTheme.Spacing.md) {
                if currentPage > 0 {
                    Button(action: {
                        AppTheme.Haptics.light()
                        withAnimation(reduceMotion ? nil : AppTheme.Animation.standard) {
                            currentPage -= 1
                        }
                    }) {
                        HStack {
                            Image(systemName: "chevron.left")
                            Text("Back")
                        }
                        .font(AppTheme.Typography.body())
                        .foregroundColor(AppTheme.Colors.textSecondary)
                    }
                }
                
                Spacer()
                
                if currentPage < pages.count - 1 {
                    Button(action: {
                        AppTheme.Haptics.medium()
                        withAnimation(reduceMotion ? nil : AppTheme.Animation.standard) {
                            currentPage += 1
                        }
                    }) {
                        HStack {
                            Text("Next")
                            Image(systemName: "chevron.right")
                        }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                } else {
                    Button(action: {
                        AppTheme.Haptics.success()
                        withAnimation(reduceMotion ? nil : AppTheme.Animation.standard) {
                            hasCompletedOnboarding = true
                        }
                    }) {
                        HStack {
                            Text("Get Started")
                            Image(systemName: "arrow.right")
                        }
                    }
                    .buttonStyle(AccentButtonStyle())
                }
            }
            .padding(.horizontal, AppTheme.Spacing.xl)
            .padding(.bottom, AppTheme.Spacing.xl)
        }
    }
}

// MARK: - Onboarding Page Model
struct OnboardingPage {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let features: [String]
}

// MARK: - Preview
#Preview {
    OnboardingView(hasCompletedOnboarding: .constant(false))
}