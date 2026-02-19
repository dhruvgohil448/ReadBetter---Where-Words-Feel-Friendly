import SwiftUI

// MARK: - Main Content View
struct ContentView: View {
    @EnvironmentObject private var progress: UserProgress
    @ObservedObject private var themeManager = ThemeManager.shared
    @ObservedObject private var dyslexiaManager = DyslexiaManager.shared
    @EnvironmentObject private var layoutMetrics: LayoutMetrics
    
    @State private var pushedScreen: Destination? = nil
    @State private var wordToPractice: Word? = nil
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    enum Destination {
        case practice
        case scan
        case progress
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
            ThemedBackground(showDecorations: true)
                .ignoresSafeArea()
            
            if let screen = pushedScreen {
                pushedScreenContent(screen)
                    .transition(AppTheme.Transition.screenPush)
            } else {
                HomeView(onNavigateToScreen: { destination, word in
                    withAnimation(navAnimation) {
                        wordToPractice = word
                        pushedScreen = destination
                    }
                })
                .transition(AppTheme.Transition.screenPush)
            }
            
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
    
    // MARK: - Pushed Screen Content
    @ViewBuilder
    private func pushedScreenContent(_ screen: Destination) -> some View {
        let onBack = { pushedScreen = nil }
        ZStack(alignment: .topLeading) {
            Group {
                switch screen {
                case .practice:
                    WordReadingView(showBackButton: true, onBack: onBack, initialWord: wordToPractice)
                case .scan:
                    ScannerView(showBackButton: true, onBack: onBack, onPracticeWord: { word in
                        withAnimation(navAnimation) {
                            wordToPractice = word
                            pushedScreen = .practice
                        }
                    })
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
}

// MARK: - Preview
#Preview {
    ContentView()
        .environmentObject(UserProgress.shared)
        .environmentObject(LayoutMetrics.shared)
        .environment(\.themeManager, ThemeManager.shared)
}
