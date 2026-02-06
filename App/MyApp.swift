import SwiftUI

@main
struct ReadBetterApp: App {
    @StateObject private var progress = UserProgress.shared
    @StateObject private var themeManager = ThemeManager.shared
    
    init() {
        // Configure initial app appearance
        configureAppearance()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(progress)
                .environment(\.themeManager, themeManager)
                .preferredColorScheme(.light)
                .onChange(of: themeManager.currentTheme) { _ in
                    // Reconfigure appearance when theme changes
                    configureAppearance()
                }
        }
    }
    
    // MARK: - Configure Appearance
    private func configureAppearance() {
        let colors = ThemeManager.shared.colors
        
        // Navigation bar appearance
        let navigationBarAppearance = UINavigationBarAppearance()
        navigationBarAppearance.configureWithOpaqueBackground()
        navigationBarAppearance.backgroundColor = UIColor(colors.cardBackground)
        navigationBarAppearance.titleTextAttributes = [
            .foregroundColor: UIColor(colors.textPrimary),
            .font: UIFont.systemFont(ofSize: 18, weight: .semibold)
        ]
        navigationBarAppearance.largeTitleTextAttributes = [
            .foregroundColor: UIColor(colors.textPrimary),
            .font: UIFont.systemFont(ofSize: 34, weight: .bold)
        ]
        
        UINavigationBar.appearance().standardAppearance = navigationBarAppearance
        UINavigationBar.appearance().compactAppearance = navigationBarAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navigationBarAppearance
        
        // Tab bar appearance
        let tabBarAppearance = UITabBarAppearance()
        tabBarAppearance.configureWithOpaqueBackground()
        tabBarAppearance.backgroundColor = UIColor(colors.cardBackground)
        
        UITabBar.appearance().standardAppearance = tabBarAppearance
        if #available(iOS 15.0, *) {
            UITabBar.appearance().scrollEdgeAppearance = tabBarAppearance
        }
        
        // Page control appearance (for stories)
        UIPageControl.appearance().currentPageIndicatorTintColor = UIColor(colors.primary)
        UIPageControl.appearance().pageIndicatorTintColor = UIColor(colors.textMuted)
    }
}
