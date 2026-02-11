import SwiftUI

// MARK: - Settings View
struct SettingsView: View {
    @ObservedObject private var themeManager = ThemeManager.shared
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    var body: some View {
        ZStack {
            // Themed background
            ThemedBackground(showDecorations: true)
            
            ScrollView {
                VStack(spacing: AppTheme.Spacing.xl) {
                    // Header
                    headerView
                    
                    // Theme Selection
                    themeSelectionSection
                    
                    // Current theme preview
                    currentThemePreview
                    
                    // About section
                    aboutSection
                }
                .padding(.horizontal, AppTheme.Spacing.contentHorizontal)
                .padding(.bottom, AppTheme.Spacing.xxl)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }
    
    // MARK: - Header View
    private var headerView: some View {
        HStack {
            GlassBackButton {
                dismiss()
            }
            
            Spacer()
            
            Text("Settings")
                .font(AppTheme.Typography.title(24))
                .foregroundColor(themeManager.colors.textPrimary)
            
            Spacer()
            
            // Placeholder for balance
            Color.clear
                .frame(width: DeviceLayout.scaled(40), height: DeviceLayout.scaled(40))
        }
        .padding(.top, AppTheme.Spacing.md)
    }
    
    // MARK: - Theme Selection Section
    private var themeSelectionSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            HStack {
                Image(systemName: "paintpalette.fill")
                    .font(AppTheme.Typography.font(size: 22 * AppTheme.Icons.scale, weight: .medium))
                    .foregroundColor(themeManager.colors.accent)
                Text("Choose Your Theme")
                    .font(AppTheme.Typography.heading(20))
                    .foregroundColor(themeManager.colors.textPrimary)
            }
            
            Text("Pick a fun theme for your reading adventure!")
                .font(AppTheme.Typography.body())
                .foregroundColor(themeManager.colors.textSecondary)
            
            // Theme cards - grid layout so all themes fit without horizontal scroll
            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: AppTheme.Spacing.md),
                    GridItem(.flexible(), spacing: AppTheme.Spacing.md),
                    GridItem(.flexible(), spacing: AppTheme.Spacing.md)
                ],
                spacing: AppTheme.Spacing.md
            ) {
                ForEach(AppThemeType.allCases) { theme in
                    ThemePreviewCard(
                        theme: theme,
                        isSelected: themeManager.currentTheme == theme
                    ) {
                        AppTheme.Haptics.medium()
                        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.3)) {
                            themeManager.setTheme(theme)
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AppTheme.Spacing.lg)
        .background(themeManager.colors.cardBackground.opacity(0.9))
        .cornerRadius(AppTheme.CornerRadius.large)
        .cardBorder(cornerRadius: AppTheme.CornerRadius.large)
    }
    
    // MARK: - Current Theme Preview
    private var currentThemePreview: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.lg) {
            // Section header
            HStack(spacing: AppTheme.Spacing.sm) {
                Image(systemName: themeManager.currentTheme.icon)
                    .font(AppTheme.Typography.font(size: 22 * AppTheme.Icons.scale, weight: .medium))
                    .foregroundColor(themeManager.colors.accent)
                Text("Current Theme")
                    .font(AppTheme.Typography.heading(20))
                    .foregroundColor(themeManager.colors.textPrimary)
            }
            
            // Theme name and description
            VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                Text(themeManager.currentTheme.rawValue)
                    .font(AppTheme.Typography.heading(24))
                    .foregroundColor(themeManager.colors.textPrimary)
                Text(themeManager.currentTheme.description)
                    .font(AppTheme.Typography.body())
                    .foregroundColor(themeManager.colors.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            Divider()
                .background(themeManager.colors.textMuted.opacity(0.3))
            
            // Color palette
            VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                Text("Color Palette")
                    .font(AppTheme.Typography.caption())
                    .foregroundColor(themeManager.colors.textMuted)
                HStack(spacing: AppTheme.Spacing.md) {
                    ColorSwatch(color: themeManager.colors.primary, label: "Primary")
                    ColorSwatch(color: themeManager.colors.accent, label: "Accent")
                    ColorSwatch(color: themeManager.colors.success, label: "Success")
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            // Syllable colors
            VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                Text("Syllable Colors")
                    .font(AppTheme.Typography.caption())
                    .foregroundColor(themeManager.colors.textMuted)
                HStack(spacing: AppTheme.Spacing.sm) {
                    ForEach(0..<6, id: \.self) { index in
                        Circle()
                            .fill(themeManager.colors.syllableColors[index])
                            .frame(width: DeviceLayout.scaled(28), height: DeviceLayout.scaled(28))
                            .overlay(
                                Circle()
                                    .stroke(themeManager.colors.textMuted.opacity(0.2), lineWidth: 1)
                            )
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            Divider()
                .background(themeManager.colors.textMuted.opacity(0.3))
            
            // Sample word
            VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                Text("Sample Word")
                    .font(AppTheme.Typography.caption())
                    .foregroundColor(themeManager.colors.textMuted)
                HStack(spacing: AppTheme.Spacing.xs) {
                    ForEach(Array(["but", "ter", "fly"].enumerated()), id: \.offset) { index, syllable in
                        Text(syllable)
                            .font(AppTheme.Typography.syllable(22))
                            .foregroundColor(themeManager.colors.textPrimary)
                            .padding(.horizontal, AppTheme.Spacing.sm)
                            .padding(.vertical, AppTheme.Spacing.xs)
                            .background(
                                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium)
                                    .fill(themeManager.colors.syllableColors[index])
                            )
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AppTheme.Spacing.lg)
        .background(themeManager.colors.cardBackground.opacity(0.9))
        .cornerRadius(AppTheme.CornerRadius.large)
        .cardBorder(cornerRadius: AppTheme.CornerRadius.large)
    }
    
    // MARK: - About Section
    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            HStack {
                Image(systemName: "info.circle.fill")
                    .font(AppTheme.Typography.font(size: 22 * AppTheme.Icons.scale, weight: .medium))
                    .foregroundColor(themeManager.colors.primary)
                Text("About ReadBetter")
                    .font(AppTheme.Typography.heading(20))
                    .foregroundColor(themeManager.colors.textPrimary)
            }
            
            VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                AboutRow(icon: "book.fill", text: "Dyslexia-friendly reading practice")
                AboutRow(icon: "waveform", text: "Syllable-based learning")
                AboutRow(icon: "mic.fill", text: "Pronunciation practice")
                AboutRow(icon: "camera.fill", text: "Scan & learn from books")
                AboutRow(icon: "star.fill", text: "Track your progress")
            }
            
            Divider()
                .padding(.vertical, AppTheme.Spacing.sm)
            
            Text("Made with love for young readers")
                .font(AppTheme.Typography.caption())
                .foregroundColor(themeManager.colors.textMuted)
                .frame(maxWidth: .infinity, alignment: .center)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AppTheme.Spacing.lg)
        .background(themeManager.colors.cardBackground.opacity(0.9))
        .cornerRadius(AppTheme.CornerRadius.large)
        .cardBorder(cornerRadius: AppTheme.CornerRadius.large)
    }
}

// MARK: - Color Swatch
struct ColorSwatch: View {
    let color: Color
    let label: String
    
    @ObservedObject var themeManager = ThemeManager.shared
    
    var body: some View {
        VStack(spacing: AppTheme.Spacing.xs) {
            RoundedRectangle(cornerRadius: AppTheme.CornerRadius.small)
                .fill(color)
                .frame(width: DeviceLayout.scaled(50), height: DeviceLayout.scaled(50))
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.CornerRadius.small)
                        .stroke(Color.white.opacity(0.3), lineWidth: 1)
                )
            
            Text(label)
                .font(AppTheme.Typography.caption(10))
                .foregroundColor(themeManager.colors.textMuted)
        }
    }
}

// MARK: - About Row
struct AboutRow: View {
    let icon: String
    let text: String
    
    @ObservedObject var themeManager = ThemeManager.shared
    
    var body: some View {
        HStack(spacing: AppTheme.Spacing.md) {
            Image(systemName: icon)
                .font(AppTheme.Typography.font(size: 18 * AppTheme.Icons.scale, weight: .regular))
                .foregroundColor(themeManager.colors.accent)
                .frame(width: 26)
            
            Text(text)
                .font(AppTheme.Typography.body(14))
                .foregroundColor(themeManager.colors.textSecondary)
            
            Spacer()
        }
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        SettingsView()
    }
}
