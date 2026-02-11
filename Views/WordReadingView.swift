import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

// MARK: - Word Reading View
struct WordReadingView: View {
    private static let wordsPerSession = 5
    
    var showBackButton: Bool = false
    var onBack: (() -> Void)? = nil
    var initialWord: Word? = nil
    
    @StateObject private var session = ReadingSession()
    @StateObject private var progress = UserProgress.shared
    @ObservedObject private var speechService = SpeechService.shared
    @ObservedObject private var speechRecognition = SpeechRecognitionService.shared
    @ObservedObject private var layoutMetrics = LayoutMetrics.shared
    @ObservedObject private var dyslexiaManager = DyslexiaManager.shared
    
    /// On iPhone with dyslexia font, shift content left to reduce leading space.
    private var wordPracticeContentOffset: CGFloat {
        (!DeviceLayout.isPad && dyslexiaManager.isEnabled) ? -10 : 0
    }
    
    @State private var words: [Word] = []
    @State private var showSyllables = false
    @State private var pronunciationResult: MatchResult?
    @State private var showPermissionAlert = false
    @State private var showRecordingError = false
    @State private var highlightedSyllableIndex: Int? = nil
    @State private var showCompletionView = false
    @State private var selectedDifficulty: Word.Difficulty = .easy
    @State private var animateWord = false
    @State private var showPointsPopup = false
    @State private var earnedPoints = 0
    @State private var showTapWordAlert = false
    @State private var showBreathScreen = true
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    /// Use ScrollView when: iPhone landscape (wider fonts can overflow in landscape)
    private var useScrollView: Bool {
        !DeviceLayout.isPad && layoutMetrics.isLandscape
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
            }
            
            if !showBreathScreen, let currentWord = session.currentWord {
                let mainContent = VStack(spacing: 0) {
                    // Header
                    headerView
                    
                    if useScrollView {
                        Spacer(minLength: AppTheme.Spacing.md)
                    } else {
                        Spacer()
                    }
                    
                    // Main Word Display
                    wordDisplaySection(word: currentWord)
                        .frame(maxWidth: .infinity)
                    
                    if useScrollView {
                        Spacer(minLength: AppTheme.Spacing.md)
                    } else {
                        Spacer()
                    }
                    
                    // Action Buttons
                    actionButtonsSection(word: currentWord)
                        .frame(maxWidth: .infinity)
                    
                    Spacer()
                        .frame(height: AppTheme.Spacing.xxl)
                }
                .frame(maxWidth: .infinity, alignment: .center)
                
                Group {
                    if useScrollView {
                        ScrollView(.vertical, showsIndicators: false) {
                            mainContent
                                .padding(.vertical, AppTheme.Spacing.md)
                        }
                    } else {
                        mainContent
                    }
                }
                .offset(x: wordPracticeContentOffset)
            } else if !showBreathScreen && showCompletionView {
                let content = VStack(spacing: 0) {
                    headerView
                    if useScrollView {
                        ScrollView(.vertical, showsIndicators: false) {
                            completionView
                                .padding(.vertical, AppTheme.Spacing.md)
                        }
                    } else {
                        completionView
                    }
                }
                content
                    .offset(x: wordPracticeContentOffset)
            } else if !showBreathScreen {
                let content = VStack(spacing: 0) {
                    headerView
                    if useScrollView {
                        ScrollView(.vertical, showsIndicators: false) {
                            difficultySelectionView
                                .padding(.vertical, AppTheme.Spacing.md)
                        }
                    } else {
                        difficultySelectionView
                    }
                }
                content
                    .offset(x: wordPracticeContentOffset)
            }
            
            // Points Animation
            if !showBreathScreen && showPointsPopup {
                VStack {
                    Spacer()
                        .frame(height: 200)
                    FloatingPoints(points: earnedPoints)
                    Spacer()
                }
                .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(reduceMotion ? nil : AppTheme.Animation.standard, value: showSyllables)
        .animation(reduceMotion ? nil : AppTheme.Animation.standard, value: session.currentWord?.id)
        .animation(reduceMotion ? nil : AppTheme.Animation.standard, value: pronunciationResult != nil)
        .toolbar(.hidden, for: .navigationBar)
        .alert("Tap the word first", isPresented: $showTapWordAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Tap the word to see its syllables before moving to the next word.")
        }
        .alert("Microphone Access Required", isPresented: $showPermissionAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Please enable microphone and speech recognition in Settings to practice pronunciation.")
        }
        .alert("Recording Error", isPresented: $showRecordingError) {
            Button("OK", role: .cancel) { }
            Button("Open Settings") {
                #if canImport(UIKit)
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    openURL(url)
                }
                #endif
            }
        } message: {
            Text(speechRecognition.errorMessage ?? "Couldn't hear you. Try again.")
        }
        .onAppear {
            if let word = initialWord, session.currentWord == nil, words.isEmpty {
                startPracticeWithWord(word)
            }
        }
        .onChange(of: scenePhase) { newPhase in
            if newPhase == .active {
                speechRecognition.refreshOfflineAvailability()
            }
        }
    }
    
    // MARK: - Header View (back button only when pushed from home, not from tab bar)
    private var headerView: some View {
        HStack {
            // Show back button only when pushed from home (showBackButton or onBack)
            if showBackButton || onBack != nil {
                GlassBackButton {
                    if session.currentWord != nil {
                        session.reset()
                        words = []
                    } else if showCompletionView {
                        showCompletionView = false
                        session.reset()
                        words = []
                    } else if let onBack = onBack {
                        onBack()
                    } else {
                        dismiss()
                    }
                }
            } else {
                Color.clear.frame(width: DeviceLayout.scaled(44), height: DeviceLayout.scaled(44))
            }
            
            Spacer()
            
            if session.currentWord != nil {
                // Progress indicator
                HStack(spacing: AppTheme.Spacing.sm) {
                    Text("\(session.wordsCompleted.count + 1)/\(words.count)")
                        .font(AppTheme.Typography.body())
                        .foregroundColor(AppTheme.Colors.textSecondary)
                    
                    ProgressRing(
                        progress: Double(session.wordsCompleted.count) / Double(max(words.count, 1)),
                        lineWidth: DeviceLayout.scaled(4),
                        size: DeviceLayout.scaled(32),
                        foregroundColor: AppTheme.Colors.primary
                    )
                }
            }
            
            Spacer()
            
            // Session points
            if session.sessionPoints > 0 {
                PointsBadge(points: session.sessionPoints)
            }
        }
        .padding(.horizontal, AppTheme.Spacing.contentHorizontal)
        .padding(.top, AppTheme.Spacing.md)
    }
    
    // MARK: - Word Display Section
    private func wordDisplaySection(word: Word) -> some View {
        VStack(spacing: AppTheme.Spacing.xl) {
            // Instruction text
            Text(instructionText)
                .font(AppTheme.Typography.body())
                .foregroundColor(AppTheme.Colors.textSecondary)
                .animation(.none, value: showSyllables)
                .animation(.none, value: speechRecognition.isRecording)
            
            // Word or Syllables Display
            if showSyllables {
                syllablesView(word: word)
            } else {
                wordView(word: word)
            }
            
            // Feedback banner
            if let result = pronunciationResult {
                pronunciationFeedbackView(result: result)
            } else if speechRecognition.isRecording {
                recordingIndicatorView
            }
            
            // Difficulty badge
            DifficultyBadge(level: difficultyLevel(for: word.difficulty))
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, AppTheme.Spacing.contentHorizontal)
    }
    
    private var instructionText: String {
        if speechRecognition.isRecording {
            return "Speak the word — I'll stop when you're done"
        } else if showSyllables {
            return "Tap each syllable to hear it, or tap the mic to practice"
        } else {
            return "Tap the word to see syllables, or tap the mic to practice"
        }
    }
    
    private func pronunciationFeedbackView(result: MatchResult) -> some View {
        VStack(spacing: AppTheme.Spacing.sm) {
            HStack(spacing: AppTheme.Spacing.sm) {
                Text(result.emoji)
                    .font(AppTheme.Typography.font(size: 24, weight: .regular))
                Text(result.feedback)
                    .font(AppTheme.Typography.body())
                    .foregroundColor(AppTheme.Colors.textPrimary)
            }
            Text("\(result.similarityPercentage)% match")
                .font(AppTheme.Typography.caption())
                .foregroundColor(AppTheme.Colors.textSecondary)
            if !result.isAccepted && session.currentAttempts < session.maxAttempts {
                Text("Listen again, then try recording")
                    .font(AppTheme.Typography.caption())
                    .foregroundColor(AppTheme.Colors.textMuted)
            }
        }
        .padding(AppTheme.Spacing.md)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium)
                .fill(AppTheme.Colors.cardBackground.opacity(0.9))
        )
        .cardBorder(cornerRadius: AppTheme.CornerRadius.medium)
    }
    
    private var recordingIndicatorView: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Image(systemName: "waveform")
                .font(AppTheme.Typography.font(size: 24 * AppTheme.Icons.scale, weight: .medium))
                .foregroundColor(AppTheme.Colors.accent)
            Text("Listening...")
                .font(AppTheme.Typography.body())
                .foregroundColor(AppTheme.Colors.textSecondary)
        }
        .padding(AppTheme.Spacing.md)
    }
    
    // MARK: - Full Word View
    private func wordView(word: Word) -> some View {
        Button(action: {
            AppTheme.Haptics.medium()
            withAnimation(reduceMotion ? nil : AppTheme.Animation.bouncy) {
                showSyllables = true
            }
        }) {
            Text(word.text)
                .font(AppTheme.Typography.wordDisplay(72))
                .tracking(AppTheme.Spacing.letterSpacingLarge)
                .foregroundColor(AppTheme.Colors.textPrimary)
                .minimumScaleFactor(0.5)
                .lineLimit(1)
                .padding(.horizontal, AppTheme.Spacing.xl)
                .padding(.vertical, AppTheme.Spacing.lg)
                .background(
                    RoundedRectangle(cornerRadius: AppTheme.CornerRadius.extraLarge)
                        .fill(AppTheme.Colors.cardBackground)
                        .shadow(
                            color: AppTheme.Shadows.large.color,
                            radius: AppTheme.Shadows.large.radius,
                            x: AppTheme.Shadows.large.x,
                            y: AppTheme.Shadows.large.y
                        )
                )
                .cardBorder(cornerRadius: AppTheme.CornerRadius.extraLarge)
                .scaleEffect(animateWord ? 1.0 : 0.9)
                .opacity(animateWord ? 1.0 : 0.0)
        }
        .buttonStyle(ScaleButtonStyle())
        .id(word.id)
        .onAppear {
            withAnimation(reduceMotion ? nil : AppTheme.Animation.bouncy.delay(0.1)) {
                animateWord = true
            }
        }
        .accessibilityLabel("Word: \(word.text)")
        .accessibilityHint("Tap to split into syllables")
    }
    
    // MARK: - Syllables View
    private func syllablesView(word: Word) -> some View {
        let syllableContent = HStack(spacing: AppTheme.Spacing.md) {
            ForEach(Array(word.syllables.enumerated()), id: \.offset) { index, syllable in
                SyllableChip(
                    syllable: syllable,
                    color: AppTheme.Colors.syllableColors[index % AppTheme.Colors.syllableColors.count],
                    isHighlighted: highlightedSyllableIndex == index
                ) {
                    highlightedSyllableIndex = index
                    speechService.speak(syllable, rate: 0.35)
                    
                    // Reset highlight after a delay
                    Task { @MainActor in
                        try? await Task.sleep(nanoseconds: 800_000_000)
                        if highlightedSyllableIndex == index {
                            highlightedSyllableIndex = nil
                        }
                    }
                }
                .transition(.scale.combined(with: .opacity))
            }
        }
        
        return syllableContent
            .frame(maxWidth: .infinity)
    }
    
    // MARK: - Action Buttons Section
    private func actionButtonsSection(word: Word) -> some View {
        idleActionButtons(word: word)
    }
    
    // MARK: - Idle Action Buttons
    private func idleActionButtons(word: Word) -> some View {
        let isCompactDyslexia = !DeviceLayout.isPad && dyslexiaManager.isEnabled
        let iconSize: CGFloat = {
            if isCompactDyslexia { return 22 }
            return DeviceLayout.isPad ? 28 : 24
        }()
        let actionRow = HStack(spacing: DeviceLayout.isPad ? AppTheme.Spacing.lg : (isCompactDyslexia ? AppTheme.Spacing.sm : AppTheme.Spacing.md)) {
                IconButton(
                    icon: "speaker.wave.2.fill",
                    size: iconSize,
                    backgroundColor: AppTheme.Colors.primary
                ) {
                    speechService.speak(word.text, rate: 0.4)
                }
                .accessibilityLabel("Hear pronunciation")
                
                IconButton(
                    icon: speechRecognition.isRecording ? "stop.fill" : "mic.fill",
                    size: iconSize,
                    backgroundColor: AppTheme.Colors.accent
                ) {
                    handleRecordTap(word: word)
                }
                .disabled(!speechRecognition.isOfflineSpeechAvailable && !speechRecognition.isRecording)
                .opacity((speechRecognition.isOfflineSpeechAvailable || speechRecognition.isRecording) ? 1 : 0.6)
                .accessibilityLabel(speechRecognition.isRecording ? "Stop recording" : "Record your pronunciation")
                .accessibilityHint(speechRecognition.isOfflineSpeechAvailable ? "" : "Add your language in Settings under Dictation Languages, then return to the app.")
                
                Button(action: { nextWord() }) {
                    HStack(spacing: AppTheme.Spacing.sm) {
                        Image(systemName: "arrow.right")
                            .font(AppTheme.Typography.font(size: (isCompactDyslexia ? 24 : 26) * AppTheme.Icons.scale, weight: .semibold))
                        Text("Next")
                            .font(AppTheme.Typography.caption(16))
                            .lineLimit(1)
                            .fixedSize(horizontal: true, vertical: false)
                    }
                    .foregroundColor(pronunciationResult?.isAccepted == true ? .white : .white.opacity(0.6))
                    .padding(.horizontal, AppTheme.Spacing.contentHorizontalLarge)
                    .padding(.vertical, AppTheme.Spacing.md)
                    .background(
                        RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium)
                            .fill(AppTheme.Colors.accent)
                    )
                }
                .buttonStyle(ScaleButtonStyle())
                .disabled(pronunciationResult?.isAccepted != true)
                .accessibilityLabel("Next word")
                
                IconButton(
                    icon: "tortoise.fill",
                    size: iconSize,
                    backgroundColor: AppTheme.Colors.primaryDark
                ) {
                    speakSlowly(word: word)
                }
                .accessibilityLabel("Hear slow pronunciation")
            }
        
        return Group {
            actionRow
                .frame(maxWidth: .infinity)
            
            if !speechRecognition.isOfflineSpeechAvailable && !speechRecognition.isRecording {
                VStack(spacing: AppTheme.Spacing.sm) {
                    Text("To use speech offline: add your language in Settings → General → Keyboard → Dictation Languages, then return to this app.")
                        .font(AppTheme.Typography.caption(12))
                        .foregroundColor(AppTheme.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                    Button("Check again") {
                        speechRecognition.refreshOfflineAvailability()
                    }
                    .font(AppTheme.Typography.caption(12))
                }
                .padding(.horizontal, AppTheme.Spacing.contentHorizontal)
                .padding(.top, AppTheme.Spacing.sm)
            }
            
            // Secondary actions
            if showSyllables {
                Button(action: {
                    AppTheme.Haptics.light()
                    withAnimation(reduceMotion ? nil : AppTheme.Animation.standard) {
                        showSyllables = false
                    }
                }) {
                    HStack(spacing: AppTheme.Spacing.sm) {
                        Image(systemName: "eye.slash.fill")
                            .font(AppTheme.Typography.font(size: isCompactDyslexia ? 12 : 14, weight: .medium))
                        Text("Hide Syllables")
                            .font(AppTheme.Typography.body(isCompactDyslexia ? 14 : 16))
                    }
                    .foregroundColor(AppTheme.Colors.textPrimary)
                    .padding(.horizontal, isCompactDyslexia ? AppTheme.Spacing.md : AppTheme.Spacing.lg)
                    .padding(.vertical, AppTheme.Spacing.sm)
                    .background(
                        Capsule()
                            .fill(AppTheme.Colors.cardBackground.opacity(0.9))
                    )
                    .overlay(
                        Capsule()
                            .stroke(AppTheme.Colors.textMuted.opacity(0.3), lineWidth: 1)
                    )
                }
                .buttonStyle(ScaleButtonStyle())
                .padding(.top, AppTheme.Spacing.md)
            }
        }
        .padding(.horizontal, AppTheme.Spacing.contentHorizontal)
    }
    
    // MARK: - Difficulty Selection View
    private var difficultySelectionView: some View {
        VStack(spacing: AppTheme.Spacing.xl) {
            Spacer()
            
            // Title
            VStack(spacing: AppTheme.Spacing.sm) {
                Text("Word Practice")
                    .font(AppTheme.Typography.title())
                    .foregroundColor(AppTheme.Colors.textPrimary)
                
                Text("Choose your level")
                    .font(AppTheme.Typography.body())
                    .foregroundColor(AppTheme.Colors.textSecondary)
            }
            
            Spacer()
            
            // Difficulty Cards
            VStack(spacing: AppTheme.Spacing.md) {
                difficultyCard(
                    difficulty: .easy,
                    title: "Easy",
                    description: "Short, common words",
                    icon: "leaf.fill",
                    color: AppTheme.Colors.success
                )
                
                difficultyCard(
                    difficulty: .medium,
                    title: "Medium",
                    description: "Longer words with more syllables",
                    icon: "flame.fill",
                    color: AppTheme.Colors.warning
                )
                
                difficultyCard(
                    difficulty: .hard,
                    title: "Hard",
                    description: "Challenging vocabulary",
                    icon: "star.fill",
                    color: AppTheme.Colors.accent
                )
            }
            
            Spacer()
        }
        .padding(.horizontal, AppTheme.Spacing.contentHorizontal)
    }
    
    // MARK: - Difficulty Card
    private func difficultyCard(difficulty: Word.Difficulty, title: String, description: String, icon: String, color: Color) -> some View {
        Button(action: {
            AppTheme.Haptics.medium()
            selectedDifficulty = difficulty
            startPractice(difficulty: difficulty)
        }) {
            HStack(spacing: AppTheme.Spacing.md) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.2))
                        .frame(width: DeviceLayout.scaled(56), height: DeviceLayout.scaled(56))
                    
                    Image(systemName: icon)
                        .font(AppTheme.Typography.font(size: 26 * AppTheme.Icons.scale, weight: .semibold))
                        .foregroundColor(color)
                }
                
                VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                    Text(title)
                        .font(AppTheme.Typography.heading(20))
                        .foregroundColor(AppTheme.Colors.textPrimary)
                    
                    Text(description)
                        .font(AppTheme.Typography.caption())
                        .foregroundColor(AppTheme.Colors.textSecondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(AppTheme.Typography.font(size: 20 * AppTheme.Icons.scale, weight: .semibold))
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
    
    // MARK: - Completion View
    private var completionView: some View {
        VStack(spacing: AppTheme.Spacing.xl) {
            Spacer()
            
            SuccessCheckmark()
            
            VStack(spacing: AppTheme.Spacing.sm) {
                Text("Great Job!")
                    .font(AppTheme.Typography.title())
                    .foregroundColor(AppTheme.Colors.textPrimary)
                
                Text("You completed \(session.wordsCompleted.count) words")
                    .font(AppTheme.Typography.body())
                    .foregroundColor(AppTheme.Colors.textSecondary)
            }
            
            // Stats
            HStack(spacing: AppTheme.Spacing.xl) {
                statItem(value: "\(session.sessionPoints)", label: "Points", icon: "star.fill", color: AppTheme.Colors.gold)
                statItem(value: "\(session.wordsCompleted.count)", label: "Words", icon: "text.word.spacing", color: AppTheme.Colors.primary)
            }
            
            Spacer()
            
            VStack(spacing: AppTheme.Spacing.md) {
                Button(action: {
                    AppTheme.Haptics.medium()
                    session.reset()
                    showCompletionView = false
                    animateWord = false
                }) {
                    Text("Practice More")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(PrimaryButtonStyle())
                
                Button(action: {
                    AppTheme.Haptics.light()
                    if let onBack = onBack {
                        onBack()
                    } else {
                        dismiss()
                    }
                }) {
                    Text("Done")
                        .font(AppTheme.Typography.body())
                        .foregroundColor(AppTheme.Colors.textSecondary)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, AppTheme.Spacing.contentHorizontal)
            .padding(.bottom, AppTheme.Spacing.xl)
        }
        .padding(.horizontal, AppTheme.Spacing.contentHorizontal)
    }
    
    // MARK: - Stat Item
    private func statItem(value: String, label: String, icon: String, color: Color) -> some View {
        VStack(spacing: AppTheme.Spacing.sm) {
            Image(systemName: icon)
                .font(AppTheme.Typography.font(size: 24, weight: .regular))
                .foregroundColor(color)
            
            Text(value)
                .font(AppTheme.Typography.heading(28))
                .foregroundColor(AppTheme.Colors.textPrimary)
            
            Text(label)
                .font(AppTheme.Typography.caption())
                .foregroundColor(AppTheme.Colors.textSecondary)
        }
        .padding(AppTheme.Spacing.md)
    }
    
    // MARK: - Helper Methods
    private func startPractice(difficulty: Word.Difficulty) {
        session.reset()
        words = WordData.randomWords(count: Self.wordsPerSession, difficulty: difficulty)
        pronunciationResult = nil
        if let firstWord = words.first {
            session.startWord(firstWord)
            animateWord = false
            showSyllables = false
        }
    }
    
    private func startPracticeWithWord(_ word: Word) {
        session.reset()
        words = [word]
        pronunciationResult = nil
        session.startWord(word)
        animateWord = false
        showSyllables = false
    }
    
    private func speakSlowly(word: Word) {
        // Speak each syllable with proper waiting between them
        speechService.speakSyllables(word.syllables, delayBetween: 0.4)
    }
    
    private func handleRecordTap(word: Word) {
        if speechRecognition.isRecording {
            speechRecognition.stopRecordingManually()
        } else {
            Task { await handleRecordingStart(word: word) }
        }
    }
    
    private func handleRecordingStart(word: Word) async {
        let authorized = await speechRecognition.requestAuthorization()
        guard authorized else {
            showPermissionAlert = true
            return
        }
        speechService.stopSpeaking()
        try? await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds for audio system to settle
        do {
            try speechRecognition.startRecordingWithAutoStop { transcribed in
                processTranscription(transcribed, for: word)
            }
        } catch {
            if speechRecognition.isRecording {
                speechRecognition.cancelRecording()
            }
            speechRecognition.errorMessage = error.localizedDescription
            showRecordingError = true
        }
    }
    
    private func processTranscription(_ transcribed: String, for word: Word) {
        let trimmed = transcribed.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty {
            if speechRecognition.errorMessage == nil {
                speechRecognition.errorMessage = "Couldn't hear you. Try again."
            }
            showRecordingError = true
            return
        }
        let result = PhoneticMatcher.shared.compare(spoken: trimmed, expected: word.text)
        pronunciationResult = result
        
        if let practiceResult = session.recordAttempt(successful: result.isAccepted) {
            if result.isAccepted {
                progress.recordWordRead(perfectPronunciation: result.isPerfect)
                progress.addPoints(practiceResult.pointsEarned, firstTry: practiceResult.wasFirstTry)
                earnedPoints = practiceResult.pointsEarned
                withAnimation { showPointsPopup = true }
                Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 1_000_000_000)
                    showPointsPopup = false
                }
                Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 1_500_000_000)
                    skipWord()
                }
            }
        }
    }
    
    private func nextWord() {
        guard pronunciationResult?.isAccepted == true else { return }
        AppTheme.Haptics.medium()
        skipWord()
    }
    
    private func skipWord() {
        pronunciationResult = nil
        // Mark current word as done (completed or skipped) so we advance to the next
        if let current = session.currentWord {
            session.wordsCompleted.append(current)
        }
        session.nextWord(from: words)
        if session.currentWord == nil {
            showCompletionView = true
        } else {
            animateWord = true
            showSyllables = false
            highlightedSyllableIndex = nil
        }
    }
    
    private func difficultyLevel(for difficulty: Word.Difficulty) -> DifficultyBadge.Level {
        switch difficulty {
        case .easy: return .easy
        case .medium: return .medium
        case .hard: return .hard
        }
    }
}

// MARK: - Preview
#Preview {
    WordReadingView()
}
