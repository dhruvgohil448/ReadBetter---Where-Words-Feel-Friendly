import SwiftUI

// MARK: - Deep Breath View
struct DeepBreathView: View {
    var onContinue: () -> Void
    
    @ObservedObject private var themeManager = ThemeManager.shared
    @ObservedObject private var dyslexiaManager = DyslexiaManager.shared
    @State private var breathScale: CGFloat = 0.85
    @State private var countdown: Int? = 3
    @State private var countdownScale: CGFloat = 0.5
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    /// Smaller countdown on iPhone when dyslexia font is on so it fits and doesn’t dominate
    private var countdownFontSize: CGFloat {
        if !DeviceLayout.isPad && dyslexiaManager.isEnabled { return 72 }
        return 120
    }
    
    private let breathDuration: Double = 4.0
    
    var body: some View {
        ZStack {
            ThemedBackground(showDecorations: true)
                .ignoresSafeArea()
            
            // Take a deep breath content (always visible)
            VStack(spacing: AppTheme.Spacing.xl) {
                Spacer()
                
                // Breathing circle graphic
                ZStack {
                    // Outer glow
                    Circle()
                        .fill(themeManager.colors.primary.opacity(0.15))
                        .frame(width: DeviceLayout.scaled(180), height: DeviceLayout.scaled(180))
                        .scaleEffect(reduceMotion ? 1.0 : breathScale)
                    
                    // Main circle
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    themeManager.colors.primary.opacity(0.6),
                                    themeManager.colors.accent.opacity(0.5)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: DeviceLayout.scaled(140), height: DeviceLayout.scaled(140))
                        .scaleEffect(reduceMotion ? 1.0 : breathScale)
                        .overlay(
                            Image(systemName: "wind")
                                .font(AppTheme.Typography.font(size: 48, weight: .light))
                                .foregroundColor(.white.opacity(0.9))
                        )
                }
                .accessibilityLabel("Breathing animation")
                .accessibilityHint("Follow the circle as it expands and contracts. Breathe in as it grows, breathe out as it shrinks.")
                
                // Text content
                VStack(spacing: AppTheme.Spacing.sm) {
                    Text("Take a deep breath")
                        .font(AppTheme.Typography.title())
                        .foregroundColor(themeManager.colors.textPrimary)
                        .multilineTextAlignment(.center)
                    
                    Text("Relax and get ready to focus")
                        .font(AppTheme.Typography.body())
                        .foregroundColor(themeManager.colors.textSecondary)
                        .multilineTextAlignment(.center)
                }
                
                Spacer()
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            
            // Countdown overlay: 3, 2, 1 (shown WITH the take a deep breath screen)
            if let count = countdown {
                VStack {
                    Text("\(count)")
                        .padding(.top, AppTheme.Spacing.xl)
                        .font(AppTheme.Typography.font(size: countdownFontSize, weight: .bold))
                        .foregroundColor(themeManager.colors.primary)
                        .scaleEffect(countdownScale)
                        .animation(reduceMotion ? nil : .easeOut(duration: 0.3), value: count)
                        .accessibilityLabel("\(count)")
                        .accessibilityAddTraits(.updatesFrequently)
                    Spacer(minLength: 0)
                }
            }
        }
        .onAppear {
            runCountdown()
        }
    }
    
    private func runCountdown() {
        Task {
            if !reduceMotion {
                startBreathingAnimation()
            }
            for count in [3, 2, 1] {
                await MainActor.run {
                    countdown = count
                    countdownScale = 0.5
                }
                withAnimation(reduceMotion ? nil : .easeOut(duration: 0.25)) {
                    countdownScale = 1.2
                }
                try? await Task.sleep(for: .seconds(1))
            }
            await MainActor.run {
                onContinue()
            }
        }
    }
    
    private func startBreathingAnimation() {
        withAnimation(
            .easeInOut(duration: breathDuration)
            .repeatForever(autoreverses: true)
        ) {
            breathScale = 1.15
        }
    }
}

// MARK: - Preview
#Preview {
    DeepBreathView { }
}
