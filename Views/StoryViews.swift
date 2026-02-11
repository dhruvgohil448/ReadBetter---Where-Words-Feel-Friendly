import SwiftUI

// MARK: - Story List View
struct StoryListView: View {
    var showBackButton: Bool = false
    var onBack: (() -> Void)? = nil
    
    @State private var selectedStory: Story?
    @State private var selectedDifficulty: Word.Difficulty?
    @State private var showBreathScreen = true
    
    @ObservedObject var themeManager = ThemeManager.shared
    @Environment(\.dismiss) private var dismiss
    
    private var filteredStories: [Story] {
        if let difficulty = selectedDifficulty {
            return StoryData.storiesLimited(for: difficulty)
        }
        // All: show 2 per level (easy, medium, hard)
        return Word.Difficulty.allCases.flatMap { StoryData.storiesLimited(for: $0) }
    }
    
    private func colorForDifficulty(_ difficulty: Word.Difficulty) -> Color {
        switch difficulty {
        case .easy: return themeManager.colors.success
        case .medium: return themeManager.colors.warning
        case .hard: return themeManager.colors.accent
        }
    }
    
    var body: some View {
        ZStack {
            if showBreathScreen {
                DeepBreathView {
                    showBreathScreen = false
                }
            } else if !showBackButton {
                ThemedBackground(showDecorations: true)
                    .ignoresSafeArea()
            }
            
            if !showBreathScreen {
            ScrollView {
                VStack(spacing: AppTheme.Spacing.lg) {
                // Header
                VStack(spacing: AppTheme.Spacing.sm) {
                    Text("Stories")
                        .font(AppTheme.Typography.title())
                        .foregroundColor(AppTheme.Colors.textPrimary)
                    
                    Text("Tap any story to start reading")
                        .font(AppTheme.Typography.body())
                        .foregroundColor(AppTheme.Colors.textSecondary)
                }
                .padding(.top, AppTheme.Spacing.md)
                
                // Difficulty filter
                difficultyFilter
                
                // Stories list
                LazyVStack(spacing: AppTheme.Spacing.md) {
                    ForEach(filteredStories) { story in
                        StoryCard(story: story) {
                            selectedStory = story
                        }
                    }
                }
                .padding(.horizontal, AppTheme.Spacing.contentHorizontal)
                }
                .padding(.bottom, AppTheme.Spacing.xxl)
            }
            .scrollContentBackground(.hidden)
            }
        }
        .overlay(alignment: .topLeading) {
            if showBackButton {
                GlassBackButton {
                    if let onBack = onBack {
                        onBack()
                    } else {
                        dismiss()
                    }
                }
                .padding(.top, DeviceLayout.isPad ? AppTheme.Spacing.md : AppTheme.Spacing.sm)
                .padding(.leading, AppTheme.Spacing.md)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .fullScreenCover(item: $selectedStory) { story in
            StoryReadingView(story: story)
        }
    }
    
    // MARK: - Difficulty Filter
    private var difficultyFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppTheme.Spacing.sm) {
                FilterChip(
                    title: "All",
                    isSelected: selectedDifficulty == nil
                ) {
                    selectedDifficulty = nil
                }
                
                ForEach(Word.Difficulty.allCases, id: \.self) { difficulty in
                    FilterChip(
                        title: difficulty.displayName,
                        isSelected: selectedDifficulty == difficulty,
                        color: colorForDifficulty(difficulty)
                    ) {
                        selectedDifficulty = difficulty
                    }
                }
            }
            .padding(.horizontal, AppTheme.Spacing.contentHorizontal)
        }
    }
}

// MARK: - Filter Chip
struct FilterChip: View {
    let title: String
    let isSelected: Bool
    var color: Color = AppTheme.Colors.primary
    var onTap: () -> Void
    
    var body: some View {
        Button(action: {
            AppTheme.Haptics.selection()
            onTap()
        }) {
            Text(title)
                .font(AppTheme.Typography.body())
                .foregroundColor(isSelected ? .white : AppTheme.Colors.textPrimary)
                .padding(.horizontal, AppTheme.Spacing.md)
                .padding(.vertical, AppTheme.Spacing.sm)
                .background(
                    Capsule()
                        .fill(isSelected ? color : AppTheme.Colors.cardBackground)
                )
                .overlay(
                    Capsule()
                        .stroke(isSelected ? Color.clear : AppTheme.Colors.textMuted.opacity(0.3), lineWidth: 1)
                )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Story Card
struct StoryCard: View {
    let story: Story
    var onTap: () -> Void
    
    @ObservedObject var themeManager = ThemeManager.shared
    
    private var difficultyColor: Color {
        switch story.difficulty {
        case .easy: return themeManager.colors.success
        case .medium: return themeManager.colors.warning
        case .hard: return themeManager.colors.accent
        }
    }
    
    var body: some View {
        Button(action: {
            AppTheme.Haptics.medium()
            onTap()
        }) {
            HStack(alignment: .center, spacing: AppTheme.Spacing.md) {
                // Icon
                ZStack {
                    RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium)
                        .fill(difficultyColor.opacity(0.2))
                        .frame(width: DeviceLayout.scaled(56), height: DeviceLayout.scaled(56))
                    
                    Image(systemName: story.icon)
                        .font(AppTheme.Typography.font(size: 26 * AppTheme.Icons.scale, weight: .semibold))
                        .foregroundColor(difficultyColor)
                }
                
                // Content - takes remaining space
                VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                    Text(story.title)
                        .font(AppTheme.Typography.heading(17))
                        .foregroundColor(AppTheme.Colors.textPrimary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                        .multilineTextAlignment(.leading)
                    
                    Text(story.subtitle)
                        .font(AppTheme.Typography.caption())
                        .foregroundColor(AppTheme.Colors.textSecondary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.85)
                    
                    HStack(spacing: AppTheme.Spacing.sm) {
                        DifficultyBadge(level: difficultyLevel(for: story.difficulty))
                        
                        Text("\(story.pageCount) pages")
                            .font(AppTheme.Typography.caption())
                            .foregroundColor(AppTheme.Colors.textMuted)
                            .lineLimit(1)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                Image(systemName: "chevron.right")
                    .font(AppTheme.Typography.font(size: 18 * AppTheme.Icons.scale, weight: .semibold))
                    .foregroundColor(AppTheme.Colors.textMuted)
            }
            .padding(AppTheme.Spacing.md)
            .background(AppTheme.Colors.cardBackground)
            .cornerRadius(AppTheme.CornerRadius.large)
            .cardBorder(cornerRadius: AppTheme.CornerRadius.large)
            .shadow(
                color: AppTheme.Shadows.medium.color,
                radius: AppTheme.Shadows.medium.radius,
                x: AppTheme.Shadows.medium.x,
                y: AppTheme.Shadows.medium.y
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
    
    private func difficultyLevel(for difficulty: Word.Difficulty) -> DifficultyBadge.Level {
        switch difficulty {
        case .easy: return .easy
        case .medium: return .medium
        case .hard: return .hard
        }
    }
}

// MARK: - Story Reading View
struct StoryReadingView: View {
    let story: Story
    
    @StateObject private var progress = UserProgress.shared
    @ObservedObject private var speechService = SpeechService.shared
    @ObservedObject private var themeManager = ThemeManager.shared
    
    @State private var currentPageIndex = 0
    @State private var showCompletion = false
    @State private var pageTransitionDirection: Edge = .trailing
    @State private var showBreathScreen = true
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    // Safe bounds-checked access to current page
    private var currentPage: StoryPage? {
        guard !story.content.isEmpty,
              currentPageIndex >= 0,
              currentPageIndex < story.content.count else {
            return nil
        }
        return story.content[currentPageIndex]
    }
    
    var body: some View {
        ZStack {
            if showBreathScreen {
                DeepBreathView {
                    showBreathScreen = false
                }
            } else {
                ThemedBackground(showDecorations: true)
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header
                    storyHeader
                    
                    // Content
                    if showCompletion {
                    completionView
                        .transition(.opacity.combined(with: .scale(scale: 0.95)))
                } else if currentPage != nil {
                    storyContent
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .id(currentPageIndex) // Forces view recreation for animation
                        .transition(.asymmetric(
                            insertion: .move(edge: pageTransitionDirection).combined(with: .opacity),
                            removal: .move(edge: pageTransitionDirection == .trailing ? .leading : .trailing).combined(with: .opacity)
                        ))
                } else {
                    // Error state - no content available
                    errorStateView
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .animation(reduceMotion ? nil : AppTheme.Animation.standard, value: currentPageIndex)
            .animation(reduceMotion ? nil : AppTheme.Animation.standard, value: showCompletion)
            }
        }
    }
    
    // MARK: - Error State View
    private var errorStateView: some View {
        VStack(spacing: AppTheme.Spacing.lg) {
            Spacer()
            
            Image(systemName: "book.closed.fill")
                .font(AppTheme.Typography.font(size: 60, weight: .regular))
                .foregroundColor(themeManager.colors.textMuted)
            
            Text("Story content unavailable")
                .font(AppTheme.Typography.heading())
                .foregroundColor(themeManager.colors.textPrimary)
            
            Text("This story doesn't have any pages to display.")
                .font(AppTheme.Typography.body())
                .foregroundColor(themeManager.colors.textSecondary)
                .multilineTextAlignment(.center)
            
            Spacer()
            
            Button(action: { dismiss() }) {
                Text("Go Back")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.horizontal, AppTheme.Spacing.xl)
            .padding(.bottom, AppTheme.Spacing.xl)
        }
        .padding(.horizontal, AppTheme.Spacing.contentHorizontalLarge)
    }
    
    // MARK: - Header
    private var storyHeader: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(AppTheme.Typography.font(size: 22 * AppTheme.Icons.scale, weight: .semibold))
                    .foregroundColor(themeManager.colors.textPrimary)
                    .frame(minWidth: DeviceLayout.scaled(44), minHeight: DeviceLayout.scaled(44))
                    .contentShape(Rectangle())
            }
            
            Spacer()
            
            // Page indicator
            Text("Page \(currentPageIndex + 1) of \(story.pageCount)")
                .font(AppTheme.Typography.caption())
                .foregroundColor(themeManager.colors.textSecondary)
            
            Spacer()
            
            // Read aloud button
            Button(action: {
                if speechService.isSpeaking {
                    speechService.stopSpeaking()
                } else if let page = currentPage {
                    speechService.speak(page.text, rate: 0.4)
                }
            }) {
                Image(systemName: speechService.isSpeaking ? "speaker.slash.fill" : "speaker.wave.2.fill")
                    .font(AppTheme.Typography.font(size: 24 * AppTheme.Icons.scale, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: DeviceLayout.scaled(44), height: DeviceLayout.scaled(44))
                    .background(Circle().fill(themeManager.colors.primary))
            }
        }
        .padding(.horizontal, AppTheme.Spacing.contentHorizontalLarge)
        .padding(.top, AppTheme.Spacing.md)
    }
    
    // MARK: - Story Content
    private var storyContent: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            // Story title
            Text(story.title)
                .font(AppTheme.Typography.heading())
                .foregroundColor(themeManager.colors.textPrimary)
                .padding(.top, AppTheme.Spacing.lg)
            
            // Progress bar with animation
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(themeManager.colors.secondaryBackground)
                        .frame(height: 8)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(themeManager.colors.primary)
                        .frame(width: story.pageCount > 0 ? geometry.size.width * CGFloat(currentPageIndex + 1) / CGFloat(story.pageCount) : 0, height: 8)
                        .animation(reduceMotion ? nil : AppTheme.Animation.standard, value: currentPageIndex)
                }
            }
            .frame(height: 8)
            .padding(.horizontal, AppTheme.Spacing.contentHorizontalLarge)
            
            // Page content with safe unwrapping
            if let page = currentPage {
                VStack(spacing: 0) {
                    // Page image - expands to fill available space (bigger)
                    Group {
                        if let imageName = page.imageName {
                            Image(imageName)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .cornerRadius(AppTheme.CornerRadius.large)
                                .shadow(
                                    color: AppTheme.Shadows.small.color,
                                    radius: AppTheme.Shadows.small.radius,
                                    x: AppTheme.Shadows.small.x,
                                    y: AppTheme.Shadows.small.y
                                )
                        } else {
                            RoundedRectangle(cornerRadius: AppTheme.CornerRadius.large)
                                .fill(themeManager.colors.secondaryBackground)
                                .frame(height: DeviceLayout.scaled(200))
                                .overlay(
                                    Image(systemName: "photo")
                                        .font(AppTheme.Typography.font(size: 40, weight: .regular))
                                        .foregroundColor(themeManager.colors.textMuted)
                                )
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.horizontal, AppTheme.Spacing.contentHorizontalLarge)
                    
                    // Story text and hint - anchored at bottom
                    VStack(spacing: AppTheme.Spacing.md) {
                        FlowingText(
                            text: page.text,
                            highlightedWords: page.highlightedWords
                        ) { word in
                            guard !word.isEmpty else { return }
                            speechService.speak(word, rate: 0.4)
                        }
                        .padding(AppTheme.Spacing.lg)
                        .background(themeManager.colors.cardBackground)
                        .cornerRadius(AppTheme.CornerRadius.large)
                        .cardBorder(cornerRadius: AppTheme.CornerRadius.large)
                        .shadow(
                            color: AppTheme.Shadows.small.color,
                            radius: AppTheme.Shadows.small.radius,
                            x: AppTheme.Shadows.small.x,
                            y: AppTheme.Shadows.small.y
                        )
                        
                        if !page.highlightedWords.isEmpty {
                            HStack(spacing: AppTheme.Spacing.xs) {
                                Image(systemName: "hand.tap.fill")
                                    .foregroundColor(themeManager.colors.accent)
                                Text("Tap highlighted words to hear them")
                                    .font(AppTheme.Typography.caption())
                                    .foregroundColor(themeManager.colors.textSecondary)
                            }
                        }
                    }
                    .padding(.horizontal, AppTheme.Spacing.contentHorizontalLarge)
                    .padding(.top, AppTheme.Spacing.lg)
                }
                .frame(maxHeight: .infinity)
            }
            
            // Navigation buttons
            navigationButtons
        }
    }
    
    // MARK: - Navigation Buttons
    private var navigationButtons: some View {
        HStack(spacing: AppTheme.Spacing.md) {
            // Previous button
            Button(action: {
                AppTheme.Haptics.light()
                if currentPageIndex > 0 {
                    pageTransitionDirection = .leading
                    withAnimation(reduceMotion ? nil : AppTheme.Animation.standard) {
                        currentPageIndex -= 1
                    }
                }
            }) {
                HStack {
                    Image(systemName: "chevron.left")
                    Text("Back")
                }
                .font(AppTheme.Typography.body())
                .foregroundColor(currentPageIndex > 0 ? themeManager.colors.primary : themeManager.colors.textMuted)
            }
            .disabled(currentPageIndex == 0)
            
            Spacer()
            
            // Next/Finish button
            Button(action: {
                AppTheme.Haptics.medium()
                if currentPageIndex < story.pageCount - 1 {
                    pageTransitionDirection = .trailing
                    withAnimation(reduceMotion ? nil : AppTheme.Animation.standard) {
                        currentPageIndex += 1
                    }
                } else {
                    completeStory()
                }
            }) {
                HStack {
                    Text(currentPageIndex < story.pageCount - 1 ? "Next" : "Finish")
                    Image(systemName: currentPageIndex < story.pageCount - 1 ? "chevron.right" : "checkmark")
                }
            }
            .buttonStyle(PrimaryButtonStyle())
        }
        .padding(.horizontal, AppTheme.Spacing.contentHorizontalLarge)
        .padding(.bottom, AppTheme.Spacing.xl)
    }
    
    // MARK: - Completion View
    private var completionView: some View {
        VStack(spacing: AppTheme.Spacing.xl) {
            Spacer()
            
            // Success checkmark with animation
            ZStack {
                Circle()
                    .fill(themeManager.colors.success)
                    .frame(width: DeviceLayout.scaled(80), height: DeviceLayout.scaled(80))
                
                Image(systemName: "checkmark")
                    .font(AppTheme.Typography.font(size: 40, weight: .bold))
                    .foregroundColor(.white)
            }
            
            VStack(spacing: AppTheme.Spacing.sm) {
                Text("Story Complete!")
                    .font(AppTheme.Typography.title())
                    .foregroundColor(themeManager.colors.textPrimary)
                
                Text("You finished \"\(story.title)\"")
                    .font(AppTheme.Typography.body())
                    .foregroundColor(themeManager.colors.textSecondary)
                
                Text("+20 points")
                    .font(AppTheme.Typography.heading())
                    .foregroundColor(themeManager.colors.gold)
            }
            
            // Practice words from story
            if !story.practiceWords.isEmpty {
                VStack(spacing: AppTheme.Spacing.md) {
                    Text("Words from this story:")
                        .font(AppTheme.Typography.body())
                        .foregroundColor(themeManager.colors.textSecondary)
                    
                    FlowLayout(spacing: AppTheme.Spacing.sm) {
                        ForEach(story.practiceWords.prefix(6), id: \.self) { word in
                            WordCard(word: word) {
                                speechService.speak(word, rate: 0.4)
                            }
                        }
                    }
                }
                .padding(AppTheme.Spacing.lg)
                .background(themeManager.colors.cardBackground)
                .cornerRadius(AppTheme.CornerRadius.large)
                .cardBorder(cornerRadius: AppTheme.CornerRadius.large)
            }
            
            Spacer()
            
            Button(action: { dismiss() }) {
                Text("Done")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.horizontal, AppTheme.Spacing.xl)
            .padding(.bottom, AppTheme.Spacing.xl)
        }
        .padding(.horizontal, AppTheme.Spacing.contentHorizontalLarge)
    }
    
    // MARK: - Methods
    private func completeStory() {
        progress.recordStoryCompleted()
        progress.addPoints(20)
        AppTheme.Haptics.success()
        showCompletion = true
    }
}

// MARK: - Flowing Text (with tappable highlighted words)
struct FlowingText: View {
    let text: String
    let highlightedWords: [String]
    var onWordTap: ((String) -> Void)?
    
    var body: some View {
        let words = text.split(separator: " ").map(String.init)
        
        FlowLayout(spacing: AppTheme.Spacing.sm) {
            ForEach(Array(words.enumerated()), id: \.offset) { index, word in
                let cleanWord = word.trimmingCharacters(in: .punctuationCharacters).lowercased()
                let isHighlighted = highlightedWords.contains { $0.lowercased() == cleanWord }
                
                if isHighlighted {
                    Button(action: {
                        AppTheme.Haptics.light()
                        onWordTap?(cleanWord)
                    }) {
                        Text(word)
                            .font(AppTheme.Typography.body(20))
                            .tracking(AppTheme.Spacing.letterSpacingMedium)
                            .foregroundColor(AppTheme.Colors.primary)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(AppTheme.Colors.primary.opacity(0.15))
                            )
                    }
                    .buttonStyle(ScaleButtonStyle())
                } else {
                    Text(word)
                        .font(AppTheme.Typography.body(20))
                        .tracking(AppTheme.Spacing.letterSpacingMedium)
                        .foregroundColor(AppTheme.Colors.textPrimary)
                        .lineSpacing(AppTheme.Spacing.lineSpacingMedium)
                }
            }
        }
    }
}

// MARK: - Flow Layout
struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(in: proposal.width ?? 0, subviews: subviews, spacing: spacing)
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(in: bounds.width, subviews: subviews, spacing: spacing)
        for (index, frame) in result.frames.enumerated() {
            let position = CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY)
            subviews[index].place(at: position, proposal: ProposedViewSize(frame.size))
        }
    }
    
    struct FlowResult {
        var size: CGSize = .zero
        var frames: [CGRect] = []
        
        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var x: CGFloat = 0
            var y: CGFloat = 0
            var rowHeight: CGFloat = 0
            
            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                
                if x + size.width > maxWidth && x > 0 {
                    x = 0
                    y += rowHeight + spacing
                    rowHeight = 0
                }
                
                frames.append(CGRect(origin: CGPoint(x: x, y: y), size: size))
                rowHeight = max(rowHeight, size.height)
                x += size.width + spacing
            }
            
            self.size = CGSize(width: maxWidth, height: y + rowHeight)
        }
    }
}

// MARK: - Preview
#Preview {
    StoryListView()
}
