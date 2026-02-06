import SwiftUI

// MARK: - Main Content View
struct ContentView: View {
    @StateObject private var progress = UserProgress.shared
    @ObservedObject private var themeManager = ThemeManager.shared
    @ObservedObject private var dyslexiaManager = DyslexiaManager.shared
    
    @State private var selectedTab: Tab = .home
    @State private var showBadgeUnlock = false
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    enum Tab: String, CaseIterable {
        case home = "Home"
        case practice = "Practice"
        case stories = "Stories"
        case scan = "Scan"
        case progress = "Progress"
        
        var icon: String {
            switch self {
            case .home: return "house.fill"
            case .practice: return "textformat.abc"
            case .stories: return "book.fill"
            case .scan: return "camera.fill"
            case .progress: return "chart.bar.fill"
            }
        }
        
        @MainActor
        func color(for theme: ThemeManager) -> Color {
            switch self {
            case .home: return theme.colors.primary
            case .practice: return theme.colors.accent
            case .stories: return theme.colors.success
            case .scan: return theme.colors.warning
            case .progress: return theme.colors.gold
            }
        }
    }
    
    var body: some View {
        Group {
            if !hasCompletedOnboarding {
                OnboardingView(hasCompletedOnboarding: $hasCompletedOnboarding)
            } else {
                mainAppView
            }
        }
    }
    
    // MARK: - Main App View
    private var mainAppView: some View {
        ZStack {
            // Content
            VStack(spacing: 0) {
                // Current tab content
                tabContent
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                
                // Custom tab bar
                customTabBar
            }
            
            // Badge unlock overlay
            if let badge = progress.showingBadgeUnlock {
                BadgeUnlockOverlay(badge: badge) {
                    withAnimation(reduceMotion ? nil : AppTheme.Animation.standard) {
                        progress.showingBadgeUnlock = nil
                    }
                }
                .transition(.opacity)
            }
        }
        .onChange(of: progress.showingBadgeUnlock) { newValue in
            if newValue != nil {
                AppTheme.Haptics.success()
            }
        }
    }
    
    // MARK: - Tab Content
    @ViewBuilder
    private var tabContent: some View {
        Group {
            switch selectedTab {
            case .home:
                HomeView()
            case .practice:
                WordReadingView()
            case .stories:
                StoryListView()
            case .scan:
                ScannerView()
            case .progress:
                ProgressView()
            }
        }
        .id(dyslexiaManager.isEnabled)
    }
    
    // MARK: - Custom Tab Bar
    private var customTabBar: some View {
        HStack(spacing: 0) {
            ForEach(Tab.allCases, id: \.self) { tab in
                TabBarButton(
                    tab: tab,
                    isSelected: selectedTab == tab,
                    themeManager: themeManager
                ) {
                    withAnimation(reduceMotion ? nil : AppTheme.Animation.spring) {
                        selectedTab = tab
                    }
                    AppTheme.Haptics.selection()
                }
            }
        }
        .padding(.horizontal, AppTheme.Spacing.sm)
        .padding(.top, AppTheme.Spacing.sm)
        .padding(.bottom, AppTheme.Spacing.md)
        .background(
            Rectangle()
                .fill(themeManager.colors.cardBackground)
                .shadow(
                    color: AppTheme.Shadows.medium.color,
                    radius: AppTheme.Shadows.medium.radius,
                    x: 0,
                    y: -4
                )
                .ignoresSafeArea()
        )
    }
}

// MARK: - Tab Bar Button
struct TabBarButton: View {
    let tab: ContentView.Tab
    let isSelected: Bool
    @ObservedObject var themeManager: ThemeManager
    let action: () -> Void
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    private var tabColor: Color {
        tab.color(for: themeManager)
    }
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                // Icon with background for selected state
                ZStack {
                    if isSelected {
                        Circle()
                            .fill(tabColor.opacity(0.15))
                            .frame(width: 48, height: 48)
                    }
                    
                    Image(systemName: tab.icon)
                        .font(AppTheme.Typography.font(size: isSelected ? 22 : 20, weight: .semibold))
                        .foregroundColor(isSelected ? tabColor : themeManager.colors.textMuted)
                }
                .frame(height: 48)
                
                // Label
                Text(tab.rawValue)
                    .font(AppTheme.Typography.caption(11))
                    .foregroundColor(isSelected ? tabColor : themeManager.colors.textMuted)
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(PlainButtonStyle())
        .accessibilityLabel(tab.rawValue)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - Preview
#Preview {
    ContentView()
}
