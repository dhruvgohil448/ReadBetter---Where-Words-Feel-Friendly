import SwiftUI

// MARK: - Deep Breath View
struct DeepBreathView: View {
    var onContinue: () -> Void
    
    @ObservedObject private var themeManager = ThemeManager.shared
    @State private var breathScale: CGFloat = 0.85
    @State private var textOpacity: Double = 0
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    private let breathDuration: Double = 4.0
    
    var body: some View {
        ZStack {
            ThemedBackground(showDecorations: true)
                .ignoresSafeArea()
            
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
                .opacity(textOpacity)
                
                Spacer()
                
                // Continue button
                Button(action: {
                    AppTheme.Haptics.medium()
                    onContinue()
                }) {
                    Text("I'm ready")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.horizontal, AppTheme.Spacing.xl)
                .padding(.bottom, AppTheme.Spacing.xxl)
                .opacity(textOpacity)
                .accessibilityLabel("I'm ready")
                .accessibilityHint("Continue to start practicing or reading")
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
        }
        .onAppear {
            withAnimation(reduceMotion ? nil : AppTheme.Animation.smooth) {
                textOpacity = 1
            }
            if !reduceMotion {
                startBreathingAnimation()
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
