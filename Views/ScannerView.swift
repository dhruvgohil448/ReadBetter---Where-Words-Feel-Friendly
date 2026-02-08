import SwiftUI
import VisionKit
import Vision

// MARK: - Scanner View
struct ScannerView: View {
    var showBackButton: Bool = false
    var onBack: (() -> Void)? = nil
    
    @StateObject private var progress = UserProgress.shared
    @ObservedObject private var speechService = SpeechService.shared
    @Environment(\.dismiss) private var dismiss
    
    @State private var showScanner = false
    @State private var scannedWords: [String] = []
    @State private var isProcessing = false
    
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    var body: some View {
        ZStack {
            if !showBackButton {
                ThemedBackground(showDecorations: true)
                    .ignoresSafeArea()
            }
            
            VStack(spacing: AppTheme.Spacing.lg) {
                // Header
                headerView
                
                if scannedWords.isEmpty {
                    emptyStateView
                } else {
                    scannedWordsView
                }
            }
            .padding(.horizontal, AppTheme.Spacing.md)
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
                .padding(.top, AppTheme.Spacing.sm)
                .padding(.leading, AppTheme.Spacing.sm)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showScanner) {
            DocumentScannerView { result in
                handleScanResult(result)
            }
        }
    }
    
    // MARK: - Header View
    private var headerView: some View {
        VStack(spacing: AppTheme.Spacing.sm) {
            Text("Scan & Learn")
                .font(AppTheme.Typography.title())
                .foregroundColor(AppTheme.Colors.textPrimary)
            
            Text("Scan any page to practice words")
                .font(AppTheme.Typography.body())
                .foregroundColor(AppTheme.Colors.textSecondary)
        }
        .padding(.top, AppTheme.Spacing.md)
    }
    
    // MARK: - Empty State View
    private var emptyStateView: some View {
        VStack(spacing: AppTheme.Spacing.xl) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(AppTheme.Colors.primary.opacity(0.1))
                    .frame(width: DeviceLayout.scaled(160), height: DeviceLayout.scaled(160))
                
                Circle()
                    .fill(AppTheme.Colors.primary.opacity(0.2))
                    .frame(width: DeviceLayout.scaled(120), height: DeviceLayout.scaled(120))
                
                Image(systemName: "doc.text.viewfinder")
                    .font(AppTheme.Typography.font(size: 50, weight: .light))
                    .foregroundColor(AppTheme.Colors.primary)
            }
            
            VStack(spacing: AppTheme.Spacing.sm) {
                Text("No words scanned yet")
                    .font(AppTheme.Typography.heading())
                    .foregroundColor(AppTheme.Colors.textPrimary)
                
                Text("Point your camera at any book, sign, or text to discover new words to practice")
                    .font(AppTheme.Typography.body())
                    .foregroundColor(AppTheme.Colors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, AppTheme.Spacing.xl)
            }
            
            Spacer()
            
            Button(action: {
                AppTheme.Haptics.medium()
                showScanner = true
            }) {
                HStack {
                    Image(systemName: "camera.fill")
                    Text("Scan a Page")
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.horizontal, AppTheme.Spacing.xl)
            .padding(.bottom, AppTheme.Spacing.xxl)
        }
    }
    
    // MARK: - Scanned Words View
    private var scannedWordsView: some View {
        VStack(spacing: AppTheme.Spacing.lg) {
            // Stats bar
            HStack {
                Text("\(scannedWords.count) words found")
                    .font(AppTheme.Typography.body())
                    .foregroundColor(AppTheme.Colors.textSecondary)
                
                Spacer()
                
                Button(action: {
                    AppTheme.Haptics.light()
                    scannedWords = []
                }) {
                    Text("Clear")
                        .font(AppTheme.Typography.caption())
                        .foregroundColor(AppTheme.Colors.error)
                }
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            
            // Words grid
            ScrollView {
                LazyVGrid(columns: [
                    GridItem(.adaptive(minimum: 100), spacing: AppTheme.Spacing.sm)
                ], spacing: AppTheme.Spacing.sm) {
                    ForEach(scannedWords, id: \.self) { word in
                        ScannedWordCard(word: word) {
                            speechService.speak(word, rate: 0.4)
                        }
                    }
                }
                .padding(.horizontal, AppTheme.Spacing.lg)
            }
            
            // Action buttons
            HStack(spacing: AppTheme.Spacing.md) {
                Button(action: {
                    AppTheme.Haptics.medium()
                    showScanner = true
                }) {
                    HStack {
                        Image(systemName: "plus")
                        Text("Scan More")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(SecondaryButtonStyle())
                
                Button(action: {
                    AppTheme.Haptics.medium()
                    practiceRandomWord()
                }) {
                    HStack {
                        Image(systemName: "shuffle")
                        Text("Random")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(PrimaryButtonStyle())
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            .padding(.bottom, AppTheme.Spacing.xl)
        }
    }
    
    // MARK: - Methods
    private func handleScanResult(_ result: Result<[String], Error>) {
        switch result {
        case .success(let words):
            // Filter and process words
            let processedWords = words
                .filter { word in
                    // Filter for reasonable word lengths
                    word.count >= 3 && word.count <= 20
                }
                .filter { word in
                    // Filter out numbers and special characters
                    word.allSatisfy { $0.isLetter }
                }
                .map { $0.lowercased() }
            
            // Remove duplicates and add to list
            let newWords = processedWords.filter { !scannedWords.contains($0) }
            
            withAnimation(reduceMotion ? nil : AppTheme.Animation.standard) {
                scannedWords.append(contentsOf: newWords)
            }
            
            if !newWords.isEmpty {
                progress.recordScanCompleted()
                AppTheme.Haptics.success()
            }
            
        case .failure(let error):
            print("Scan error: \(error)")
            AppTheme.Haptics.error()
        }
    }
    
    private func practiceRandomWord() {
        if let randomWord = scannedWords.randomElement() {
            speechService.speak(randomWord, rate: 0.4)
        }
    }
}

// MARK: - Scanned Word Card
struct ScannedWordCard: View {
    let word: String
    var onTap: () -> Void
    
    var body: some View {
        Button(action: {
            AppTheme.Haptics.light()
            onTap()
        }) {
            Text(word)
                .font(AppTheme.Typography.body())
                .tracking(AppTheme.Spacing.letterSpacingSmall)
                .foregroundColor(AppTheme.Colors.textPrimary)
                .padding(.horizontal, AppTheme.Spacing.md)
                .padding(.vertical, AppTheme.Spacing.sm)
                .frame(maxWidth: .infinity)
                .background(AppTheme.Colors.cardBackground)
                .cornerRadius(AppTheme.CornerRadius.medium)
                .shadow(
                    color: AppTheme.Shadows.small.color,
                    radius: AppTheme.Shadows.small.radius,
                    x: AppTheme.Shadows.small.x,
                    y: AppTheme.Shadows.small.y
                )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Document Scanner View (UIKit Wrapper)
struct DocumentScannerView: UIViewControllerRepresentable {
    var onScanComplete: (Result<[String], Error>) -> Void
    
    @Environment(\.dismiss) private var dismiss
    
    func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
        let scanner = VNDocumentCameraViewController()
        scanner.delegate = context.coordinator
        return scanner
    }
    
    func updateUIViewController(_ uiViewController: VNDocumentCameraViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(onScanComplete: onScanComplete, dismiss: dismiss)
    }
    
    final class Coordinator: NSObject, VNDocumentCameraViewControllerDelegate, @unchecked Sendable {
        private let onScanComplete: (Result<[String], Error>) -> Void
        private let dismissAction: DismissAction
        
        init(onScanComplete: @escaping (Result<[String], Error>) -> Void, dismiss: DismissAction) {
            self.onScanComplete = onScanComplete
            self.dismissAction = dismiss
            super.init()
        }
        
        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan) {
            // Extract text from all pages synchronously
            var allWords: [String] = []
            
            for pageIndex in 0..<scan.pageCount {
                let image = scan.imageOfPage(at: pageIndex)
                if let words = Self.extractText(from: image) {
                    allWords.append(contentsOf: words)
                }
            }
            
            // Deliver result and dismiss
            let result: Result<[String], Error> = .success(allWords)
            Task { @MainActor in
                deliverResult(result)
            }
        }
        
        func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
            Task { @MainActor in
                dismissScanner()
            }
        }
        
        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFailWithError error: Error) {
            Task { @MainActor in
                deliverResult(.failure(error))
            }
        }
        
        @MainActor
        private func deliverResult(_ result: Result<[String], Error>) {
            onScanComplete(result)
            dismissAction()
        }
        
        @MainActor
        private func dismissScanner() {
            dismissAction()
        }
        
        private static func extractText(from image: UIImage) -> [String]? {
            guard let cgImage = image.cgImage else { return nil }
            
            let requestHandler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true
            
            do {
                try requestHandler.perform([request])
                
                guard let observations = request.results else { return nil }
                
                var words: [String] = []
                
                for observation in observations {
                    if let topCandidate = observation.topCandidates(1).first {
                        let text = topCandidate.string
                        // Split into words
                        let extractedWords = text.components(separatedBy: .whitespaces)
                            .map { $0.trimmingCharacters(in: .punctuationCharacters) }
                            .filter { !$0.isEmpty }
                        words.append(contentsOf: extractedWords)
                    }
                }
                
                return words
                
            } catch {
                print("Text recognition error: \(error)")
                return nil
            }
        }
    }
}

// MARK: - Preview
#Preview {
    ScannerView()
}
