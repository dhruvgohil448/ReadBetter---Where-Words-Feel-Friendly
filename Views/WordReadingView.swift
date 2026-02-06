import SwiftUI

// MARK: - Word Reading View
struct WordReadingView: View {
    @StateObject private var session = ReadingSession()
    @StateObject private var progress = UserProgress.shared
    @ObservedObject private var speechService = SpeechService.shared
    @ObservedObject private var speechRecognition = SpeechRecognitionService.shared
    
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
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    var body: some View {
        ZStack {
            // Background
            AppTheme.Colors.background
                .ignoresSafeArea()
            
            if let currentWord = session.currentWord {
                VStack(spacing: 0) {
                    // Header
                    headerView
                    
                    Spacer()
                    
                    // Main Word Display
                    wordDisplaySection(word: currentWord)
                    
                    Spacer()
                    
                    // Action Buttons
                    actionButtonsSection(word: currentWord)
                    
                    Spacer()
                        .frame(height: AppTheme.Spacing.xxl)
                }
            } else if showCompletionView {
                completionView
            } else {
                difficultySelectionView
            }
            
            // Points Animation
            if showPointsPopup {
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
        .navigationBarBackButtonHidden(true)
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
        } message: {
            Text(speechRecognition.errorMessage ?? "Couldn't hear you. Try again.")
        }
    }
    
    // MARK: - Header View
    private var headerView: some View {
        HStack {
            Button(action: {
                AppTheme.Haptics.light()
                if session.currentWord != nil {
                    session.reset()
                    words = []
                } else {
                    dismiss()
                }
            }) {
                Image(systemName: "chevron.left")
                    .font(AppTheme.Typography.font(size: 20, weight: .semibold))
                    .foregroundColor(AppTheme.Colors.textPrimary)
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
                        lineWidth: 4,
                        size: 32,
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
        .padding(.horizontal, AppTheme.Spacing.lg)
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
        .padding(.horizontal, AppTheme.Spacing.lg)
    }
    
    private var recordingIndicatorView: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Image(systemName: "waveform")
                .font(AppTheme.Typography.font(size: 20, weight: .medium))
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
                .font(AppTheme.Typography.wordDisplay(56))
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
        HStack(spacing: AppTheme.Spacing.md) {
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
        .padding(.horizontal, AppTheme.Spacing.lg)
    }
    
    // MARK: - Action Buttons Section
    private func actionButtonsSection(word: Word) -> some View {
        idleActionButtons(word: word)
    }
    
    // MARK: - Idle Action Buttons
    private func idleActionButtons(word: Word) -> some View {
        Group {
            // Main action row
            HStack(spacing: AppTheme.Spacing.lg) {
                IconButton(
                    icon: "speaker.wave.2.fill",
                    size: 28,
                    backgroundColor: AppTheme.Colors.primary
                ) {
                    speechService.speak(word.text, rate: 0.4)
                }
                .accessibilityLabel("Hear pronunciation")
                
                IconButton(
                    icon: speechRecognition.isRecording ? "stop.fill" : "mic.fill",
                    size: 28,
                    backgroundColor: AppTheme.Colors.accent
                ) {
                    handleRecordTap(word: word)
                }
                .accessibilityLabel(speechRecognition.isRecording ? "Stop recording" : "Record your pronunciation")
                
                Button(action: { nextWord() }) {
                    HStack(spacing: AppTheme.Spacing.sm) {
                        Image(systemName: "arrow.right")
                            .font(AppTheme.Typography.font(size: 20, weight: .semibold))
                        Text("Next")
                            .font(AppTheme.Typography.body())
                    }
                    .foregroundColor(pronunciationResult?.isAccepted == true ? .white : .white.opacity(0.6))
                    .padding(.horizontal, AppTheme.Spacing.lg)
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
                    size: 28,
                    backgroundColor: AppTheme.Colors.primaryDark
                ) {
                    speakSlowly(word: word)
                }
                .accessibilityLabel("Hear slow pronunciation")
            }
            
            // Secondary actions
            HStack(spacing: AppTheme.Spacing.lg) {
                if showSyllables {
                    Button(action: {
                        AppTheme.Haptics.light()
                        withAnimation(reduceMotion ? nil : AppTheme.Animation.standard) {
                            showSyllables = false
                        }
                    }) {
                        Text("Hide Syllables")
                            .font(AppTheme.Typography.caption())
                            .foregroundColor(AppTheme.Colors.textSecondary)
                    }
                }
                
                Button(action: {
                    AppTheme.Haptics.light()
                    skipWord()
                }) {
                    Text("Skip Word")
                        .font(AppTheme.Typography.caption())
                        .foregroundColor(AppTheme.Colors.textMuted)
                }
            }
        }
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
            .padding(.horizontal, AppTheme.Spacing.lg)
            
            Spacer()
            
            // Back button
            Button(action: {
                dismiss()
            }) {
                Text("Go Back")
                    .font(AppTheme.Typography.body())
                    .foregroundColor(AppTheme.Colors.textSecondary)
            }
            .padding(.bottom, AppTheme.Spacing.xl)
        }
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
                        .frame(width: 56, height: 56)
                    
                    Image(systemName: icon)
                        .font(AppTheme.Typography.font(size: 24, weight: .semibold))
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
                    .font(AppTheme.Typography.font(size: 16, weight: .semibold))
                    .foregroundColor(AppTheme.Colors.textMuted)
            }
            .padding(AppTheme.Spacing.md)
            .background(AppTheme.Colors.cardBackground)
            .cornerRadius(AppTheme.CornerRadius.large)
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
                    dismiss()
                }) {
                    Text("Done")
                        .font(AppTheme.Typography.body())
                        .foregroundColor(AppTheme.Colors.textSecondary)
                }
            }
            .padding(.horizontal, AppTheme.Spacing.xl)
            .padding(.bottom, AppTheme.Spacing.xl)
        }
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
        words = WordData.randomWords(count: 5, difficulty: difficulty)
        pronunciationResult = nil
        if let firstWord = words.first {
            session.startWord(firstWord)
            animateWord = false
            showSyllables = false
        }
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
            speechRecognition.errorMessage = "Couldn't hear you. Try again."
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
            animateWord = false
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
