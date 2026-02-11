import SwiftUI

// MARK: - Main Content View
struct ContentView: View {
    @EnvironmentObject private var progress: UserProgress
    @ObservedObject private var themeManager = ThemeManager.shared
    @ObservedObject private var dyslexiaManager = DyslexiaManager.shared
    @EnvironmentObject private var layoutMetrics: LayoutMetrics
    
    @State private var selectedTab: Tab = .home
    @State private var pushedScreen: Tab? = nil  // When set, show full screen (no tab bar) from home
    @State private var wordToPractice: Word? = nil  // When set with .practice, start with this word (e.g. Word of Day)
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
        GeometryReader { geometry in
            Group {
                if !hasCompletedOnboarding {
                    OnboardingView(hasCompletedOnboarding: $hasCompletedOnboarding)
                } else {
                    mainAppView
                }
            }
            .onAppear {
                layoutMetrics.update(size: geometry.size)
            }
            .onChange(of: geometry.size) { newSize in
                layoutMetrics.update(size: newSize)
            }
        }
        .background(ThemedBackground(showDecorations: true).ignoresSafeArea())
    }
    
    /// Smooth navigation animation (respects reduce motion)
    private var navAnimation: SwiftUI.Animation? {
        reduceMotion ? nil : AppTheme.Animation.navigation
    }
    
    // MARK: - Main App View
    private var mainAppView: some View {
        ZStack {
            // Themed background for all tab screens
            ThemedBackground(showDecorations: true)
                .ignoresSafeArea()
            
            if let screen = pushedScreen {
                // Full-screen view pushed from home or Scan tab on iPad (no tab bar)
                pushedScreenContent(screen)
                    .transition(AppTheme.Transition.screenPush)
            } else {
                // Tab-based content with tab bar
                VStack(spacing: 0) {
                    tabContent
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    
                    customTabBar
                }
                .transition(AppTheme.Transition.screenPush)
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
        .animation(navAnimation, value: pushedScreen)
        .onChange(of: pushedScreen) { newScreen in
            if newScreen != .practice {
                wordToPractice = nil
            }
        }
        .onChange(of: progress.showingBadgeUnlock) { newValue in
            if newValue != nil {
                AppTheme.Haptics.success()
            }
        }
    }
    
    // MARK: - Pushed Screen Content (full screen from home, no tab bar)
    @ViewBuilder
    private func pushedScreenContent(_ screen: Tab) -> some View {
        let onBack = { pushedScreen = nil }
        ZStack(alignment: .topLeading) {
            Group {
                switch screen {
                case .home:
                    EmptyView()
                case .practice:
                    WordReadingView(showBackButton: true, onBack: onBack, initialWord: wordToPractice)
                case .stories:
                    StoryListView(showBackButton: true, onBack: onBack)
                case .scan:
                    ScannerView(showBackButton: true, onBack: onBack)
                case .progress:
                    ProgressView(showBackButton: true, onBack: onBack)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 30)
                .onEnded { value in
                    // Swipe right (finger moves right) to go back to previous screen
                    let horizontalSwipe = abs(value.translation.width) > abs(value.translation.height)
                    if horizontalSwipe && value.translation.width > 80 {
                        AppTheme.Haptics.light()
                        withAnimation(navAnimation) {
                            pushedScreen = nil
                        }
                    }
                }
        )
    }
    
    // MARK: - Tab Content
    @ViewBuilder
    private var tabContent: some View {
        Group {
            switch selectedTab {
            case .home:
                HomeView(
                    selectedTab: $selectedTab,
                    onNavigateToScreen: { tab, word in
                        withAnimation(navAnimation) {
                            wordToPractice = word
                            // Scan tab: show in tab view so tab bar stays visible (iPad and iPhone)
                            if tab == .scan {
                                selectedTab = .scan
                                pushedScreen = nil
                            } else {
                                pushedScreen = tab
                            }
                        }
                    }
                )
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
        .transition(AppTheme.Transition.tabSwitch)
        .animation(navAnimation, value: selectedTab)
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
        .padding(.horizontal, AppTheme.Spacing.tabBarHorizontal)
        .padding(.top, AppTheme.Spacing.xs)
        .padding(.bottom, AppTheme.Spacing.sm)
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
    
    private var iconSize: CGFloat {
        DeviceLayout.isPad ? DeviceLayout.scaled(32) : 28
    }
    
    private var iconFontSize: CGFloat {
        let base = DeviceLayout.isPad ? (isSelected ? 18 : 16) : (isSelected ? 16 : 14)
        return CGFloat(base) * AppTheme.Icons.scale
    }
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: DeviceLayout.isPad ? 2 : 1) {
                // Icon with background for selected state
                ZStack {
                    if isSelected {
                        Circle()
                            .fill(tabColor.opacity(0.15))
                            .frame(width: iconSize, height: iconSize)
                    }
                    
                    Image(systemName: tab.icon)
                        .font(AppTheme.Typography.font(size: iconFontSize, weight: .semibold))
                        .foregroundColor(isSelected ? tabColor : themeManager.colors.textMuted)
                }
                .frame(height: iconSize)
                
                // Label
                Text(tab.rawValue)
                    .font(AppTheme.Typography.caption(DeviceLayout.isPad ? 10 : 9))
                    .foregroundColor(isSelected ? tabColor : themeManager.colors.textMuted)
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(FeedbackPlainButtonStyle())
        .accessibilityLabel(tab.rawValue)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - Preview
#Preview {
    ContentView()
        .environmentObject(UserProgress.shared)
        .environmentObject(LayoutMetrics.shared)
        .environment(\.themeManager, ThemeManager.shared)
}
