# Claude Code Prompt: Kotoba iOS App (kotoba-ios)

## Project Context
This is the iOS app for Kotoba, a Japanese vocabulary learning app that uses home screen widgets for passive vocabulary reinforcement. The full project context is in `project-context.md` - please read it first.

## Repository: kotoba-ios
Native iOS app built with SwiftUI and WidgetKit that consumes the kotoba-api backend.

---

## Development Goals

### MVP Scope
Build a fully functional iOS app that:
- Authenticates users (register, login, JWT storage)
- Displays daily vocabulary with detailed explanations
- Implements home screen widget with daily word
- Allows users to skip words they already know
- Tracks learning progress and streak
- Provides placement test to determine starting level
- Supports widget deep linking into app

### Non-Goals for MVP
- ❌ iPad optimization
- ❌ Apple Watch companion
- ❌ Social features
- ❌ Dark mode customization (basic support only)
- ❌ Accessibility features beyond default
- ❌ In-app purchases (use StoreKit but basic implementation)

---

## Phase 1: Project Setup & Foundation

### Task 1.1: Create Xcode Project
1. Open Xcode → Create new project
2. Choose "App" template
3. Configuration:
   - Product Name: Kotoba
   - Team: Your Apple Developer account
   - Organization Identifier: `com.erwin` (or your preference)
   - Bundle Identifier: `com.erwin.kotoba`
   - Interface: SwiftUI
   - Language: Swift
   - Minimum Deployment: iOS 16.0

4. Create project structure:
```
kotoba-ios/
├── Kotoba/
│   ├── KotobaApp.swift
│   ├── ContentView.swift
│   ├── Models/
│   │   ├── User.swift
│   │   ├── Vocabulary.swift
│   │   ├── Progress.swift
│   │   └── PlacementTest.swift
│   ├── Views/
│   │   ├── Auth/
│   │   │   ├── LoginView.swift
│   │   │   └── RegisterView.swift
│   │   ├── Onboarding/
│   │   │   └── PlacementTestView.swift
│   │   ├── Home/
│   │   │   ├── HomeView.swift
│   │   │   └── WordDetailView.swift
│   │   ├── Progress/
│   │   │   └── ProgressView.swift
│   │   └── Settings/
│   │       └── SettingsView.swift
│   ├── ViewModels/
│   │   ├── AuthViewModel.swift
│   │   ├── VocabularyViewModel.swift
│   │   └── ProgressViewModel.swift
│   ├── Services/
│   │   ├── APIService.swift
│   │   ├── AuthService.swift
│   │   └── KeychainService.swift
│   ├── Utilities/
│   │   └── Constants.swift
│   └── Assets.xcassets/
├── KotobaWidget/
│   ├── KotobaWidget.swift
│   ├── KotobaWidgetBundle.swift
│   └── Assets.xcassets/
└── KotobaTests/
```

### Task 1.2: Configure App Settings
1. Set deployment target to iOS 16.0
2. Enable required capabilities:
   - App Groups (for widget data sharing)
3. Configure URL Scheme for deep linking:
   - Identifier: `kotoba`
   - URL Scheme: `kotoba`

### Task 1.3: Add Widget Extension
1. File → New → Target
2. Choose "Widget Extension"
3. Product Name: KotobaWidget
4. Include Configuration Intent: No (for MVP)
5. Activate scheme when prompted

### Task 1.4: Dependencies (if needed)
For MVP, use standard libraries only:
- Foundation
- SwiftUI
- WidgetKit
- Combine

Optional (add if needed):
- KeychainAccess (for secure token storage)

---

## Phase 2: Data Models

### Task 2.1: User Model
```swift
// Models/User.swift
struct User: Codable, Identifiable {
    let id: String
    let email: String
    var currentJLPTLevel: String
    let createdAt: Date
    let updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id, email
        case currentJLPTLevel = "current_jlpt_level"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}
```

### Task 2.2: Vocabulary Model
```swift
// Models/Vocabulary.swift
struct Vocabulary: Codable, Identifiable {
    let id: String
    let word: String
    let reading: String
    let shortMeaning: String
    let detailedExplanation: String
    let exampleSentences: [String]
    let usageNotes: String?
    let jlptLevel: String
    let indexPosition: Int
    let createdAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id, word, reading
        case shortMeaning = "short_meaning"
        case detailedExplanation = "detailed_explanation"
        case exampleSentences = "example_sentences"
        case usageNotes = "usage_notes"
        case jlptLevel = "jlpt_level"
        case indexPosition = "index_position"
        case createdAt = "created_at"
    }
}
```

### Task 2.3: Progress Model
```swift
// Models/Progress.swift
struct UserProgress: Codable {
    let currentVocabIndex: Int
    let currentLevel: String
    let streakDays: Int
    let lastStudyDate: Date?
    let wordsLearned: Int
    let wordsSkipped: Int
    let totalWordsInLevel: Int
    
    enum CodingKeys: String, CodingKey {
        case currentVocabIndex = "current_vocab_index"
        case currentLevel = "current_level"
        case streakDays = "streak_days"
        case lastStudyDate = "last_study_date"
        case wordsLearned = "words_learned"
        case wordsSkipped = "words_skipped"
        case totalWordsInLevel = "total_words_in_level"
    }
}
```

### Task 2.4: API Response Models
```swift
// Models/APIResponses.swift
struct AuthResponse: Codable {
    let user: User
    let token: String
}

struct DailyWordResponse: Codable {
    let vocabulary: Vocabulary
    let progress: UserProgress
}

struct PlacementTestQuestion: Codable, Identifiable {
    let id: String
    let question: String
    let options: [String]
    let difficulty: String
}

struct PlacementTestSubmission: Codable {
    let answers: [String: String]  // questionID: selectedAnswer
}

struct PlacementTestResult: Codable {
    let score: Int
    let totalQuestions: Int
    let assignedLevel: String
    let breakdown: [String: Int]
    
    enum CodingKeys: String, CodingKey {
        case score
        case totalQuestions = "total_questions"
        case assignedLevel = "assigned_level"
        case breakdown
    }
}
```

---

## Phase 3: Networking Layer

### Task 3.1: API Configuration
```swift
// Utilities/Constants.swift
struct APIConstants {
    #if DEBUG
    static let baseURL = "http://localhost:8080/api"
    #else
    static let baseURL = "https://your-production-api.com/api"
    #endif
    
    static let authRegister = "/auth/register"
    static let authLogin = "/auth/login"
    static let authMe = "/auth/me"
    static let vocabDaily = "/vocab/daily"
    static let vocabSkip = "/vocab/%@/skip"  // %@ will be replaced with vocab ID
    static let progress = "/progress"
    static let placementTest = "/placement-test"
    static let placementTestSubmit = "/placement-test/submit"
}

struct AppGroupConstants {
    static let groupIdentifier = "group.com.erwin.kotoba"
    static let widgetVocabKey = "widget_current_vocab"
}
```

### Task 3.2: API Service
```swift
// Services/APIService.swift
enum APIError: Error {
    case invalidURL
    case networkError(Error)
    case decodingError(Error)
    case unauthorized
    case serverError(String)
}

class APIService {
    static let shared = APIService()
    private let decoder = JSONDecoder()
    
    private init() {
        // Configure date decoder
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
        decoder.dateDecodingStrategy = .formatted(dateFormatter)
    }
    
    func request<T: Decodable>(
        endpoint: String,
        method: String = "GET",
        body: Data? = nil,
        requiresAuth: Bool = false
    ) async throws -> T {
        guard let url = URL(string: APIConstants.baseURL + endpoint) else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Add auth token if required
        if requiresAuth {
            if let token = KeychainService.shared.getToken() {
                request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            } else {
                throw APIError.unauthorized
            }
        }
        
        if let body = body {
            request.httpBody = body
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.networkError(NSError(domain: "", code: -1))
            }
            
            if httpResponse.statusCode == 401 {
                throw APIError.unauthorized
            }
            
            if httpResponse.statusCode >= 400 {
                let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
                throw APIError.serverError(errorMessage)
            }
            
            let decoded = try decoder.decode(T.self, from: data)
            return decoded
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError.networkError(error)
        }
    }
}
```

### Task 3.3: Auth Service
```swift
// Services/AuthService.swift
class AuthService {
    static let shared = AuthService()
    
    func register(email: String, password: String) async throws -> AuthResponse {
        let body = ["email": email, "password": password]
        let bodyData = try JSONEncoder().encode(body)
        
        return try await APIService.shared.request(
            endpoint: APIConstants.authRegister,
            method: "POST",
            body: bodyData
        )
    }
    
    func login(email: String, password: String) async throws -> AuthResponse {
        let body = ["email": email, "password": password]
        let bodyData = try JSONEncoder().encode(body)
        
        return try await APIService.shared.request(
            endpoint: APIConstants.authLogin,
            method: "POST",
            body: bodyData
        )
    }
    
    func getCurrentUser() async throws -> User {
        let response: AuthResponse = try await APIService.shared.request(
            endpoint: APIConstants.authMe,
            requiresAuth: true
        )
        return response.user
    }
}
```

### Task 3.4: Keychain Service
```swift
// Services/KeychainService.swift
import Security
import Foundation

class KeychainService {
    static let shared = KeychainService()
    private let tokenKey = "kotoba_auth_token"
    
    func saveToken(_ token: String) {
        let data = Data(token.utf8)
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: tokenKey,
            kSecValueData as String: data
        ]
        
        SecItemDelete(query as CFDictionary)  // Delete old token if exists
        SecItemAdd(query as CFDictionary, nil)
    }
    
    func getToken() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: tokenKey,
            kSecReturnData as String: true
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess,
              let data = result as? Data,
              let token = String(data: data, encoding: .utf8) else {
            return nil
        }
        
        return token
    }
    
    func deleteToken() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: tokenKey
        ]
        SecItemDelete(query as CFDictionary)
    }
}
```

---

## Phase 4: Authentication Flow

### Task 4.1: Auth ViewModel
```swift
// ViewModels/AuthViewModel.swift
@MainActor
class AuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    init() {
        checkAuthStatus()
    }
    
    func checkAuthStatus() {
        if KeychainService.shared.getToken() != nil {
            Task {
                do {
                    currentUser = try await AuthService.shared.getCurrentUser()
                    isAuthenticated = true
                } catch {
                    // Token expired or invalid
                    logout()
                }
            }
        }
    }
    
    func register(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let response = try await AuthService.shared.register(email: email, password: password)
            KeychainService.shared.saveToken(response.token)
            currentUser = response.user
            isAuthenticated = true
        } catch {
            errorMessage = "Registration failed: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func login(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let response = try await AuthService.shared.login(email: email, password: password)
            KeychainService.shared.saveToken(response.token)
            currentUser = response.user
            isAuthenticated = true
        } catch {
            errorMessage = "Login failed: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func logout() {
        KeychainService.shared.deleteToken()
        currentUser = nil
        isAuthenticated = false
    }
}
```

### Task 4.2: Login View
```swift
// Views/Auth/LoginView.swift
struct LoginView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @State private var email = ""
    @State private var password = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Kotoba")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                TextField("Email", text: $email)
                    .textFieldStyle(.roundedBorder)
                    .autocapitalization(.none)
                    .keyboardType(.emailAddress)
                
                SecureField("Password", text: $password)
                    .textFieldStyle(.roundedBorder)
                
                if let error = authVM.errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.caption)
                }
                
                Button(action: {
                    Task {
                        await authVM.login(email: email, password: password)
                    }
                }) {
                    if authVM.isLoading {
                        ProgressView()
                    } else {
                        Text("Login")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                }
                .disabled(authVM.isLoading)
                
                NavigationLink(destination: RegisterView()) {
                    Text("Don't have an account? Register")
                        .font(.caption)
                }
            }
            .padding()
        }
    }
}
```

### Task 4.3: Register View
```swift
// Views/Auth/RegisterView.swift
struct RegisterView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.dismiss) var dismiss
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Create Account")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            TextField("Email", text: $email)
                .textFieldStyle(.roundedBorder)
                .autocapitalization(.none)
                .keyboardType(.emailAddress)
            
            SecureField("Password", text: $password)
                .textFieldStyle(.roundedBorder)
            
            SecureField("Confirm Password", text: $confirmPassword)
                .textFieldStyle(.roundedBorder)
            
            if let error = authVM.errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .font(.caption)
            }
            
            Button(action: {
                guard password == confirmPassword else {
                    authVM.errorMessage = "Passwords don't match"
                    return
                }
                
                Task {
                    await authVM.register(email: email, password: password)
                    if authVM.isAuthenticated {
                        dismiss()
                    }
                }
            }) {
                if authVM.isLoading {
                    ProgressView()
                } else {
                    Text("Register")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
            }
            .disabled(authVM.isLoading)
            
            Spacer()
        }
        .padding()
    }
}
```

---

## Phase 5: Placement Test

### Task 5.1: Placement Test ViewModel
```swift
// ViewModels/PlacementTestViewModel.swift
@MainActor
class PlacementTestViewModel: ObservableObject {
    @Published var questions: [PlacementTestQuestion] = []
    @Published var currentQuestionIndex = 0
    @Published var selectedAnswers: [String: String] = [:]  // questionID: answer
    @Published var isLoading = false
    @Published var testResult: PlacementTestResult?
    @Published var errorMessage: String?
    
    func loadQuestions() async {
        isLoading = true
        
        do {
            let response: [String: [PlacementTestQuestion]] = try await APIService.shared.request(
                endpoint: APIConstants.placementTest,
                requiresAuth: true
            )
            questions = response["questions"] ?? []
        } catch {
            errorMessage = "Failed to load questions: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func selectAnswer(questionID: String, answer: String) {
        selectedAnswers[questionID] = answer
    }
    
    func submitTest() async {
        isLoading = true
        
        do {
            let submission = PlacementTestSubmission(answers: selectedAnswers)
            let bodyData = try JSONEncoder().encode(submission)
            
            testResult = try await APIService.shared.request(
                endpoint: APIConstants.placementTestSubmit,
                method: "POST",
                body: bodyData,
                requiresAuth: true
            )
        } catch {
            errorMessage = "Failed to submit test: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    var currentQuestion: PlacementTestQuestion? {
        guard currentQuestionIndex < questions.count else { return nil }
        return questions[currentQuestionIndex]
    }
    
    var progress: Double {
        guard !questions.isEmpty else { return 0 }
        return Double(selectedAnswers.count) / Double(questions.count)
    }
}
```

### Task 5.2: Placement Test View
```swift
// Views/Onboarding/PlacementTestView.swift
struct PlacementTestView: View {
    @StateObject private var vm = PlacementTestViewModel()
    @EnvironmentObject var authVM: AuthViewModel
    @State private var showResult = false
    
    var body: some View {
        VStack {
            if vm.isLoading {
                ProgressView("Loading...")
            } else if let result = vm.testResult {
                TestResultView(result: result)
            } else if let question = vm.currentQuestion {
                QuestionView(
                    question: question,
                    selectedAnswer: vm.selectedAnswers[question.id],
                    onSelectAnswer: { answer in
                        vm.selectAnswer(questionID: question.id, answer: answer)
                    }
                )
                
                HStack {
                    if vm.currentQuestionIndex > 0 {
                        Button("Previous") {
                            vm.currentQuestionIndex -= 1
                        }
                    }
                    
                    Spacer()
                    
                    if vm.currentQuestionIndex < vm.questions.count - 1 {
                        Button("Next") {
                            vm.currentQuestionIndex += 1
                        }
                        .disabled(vm.selectedAnswers[question.id] == nil)
                    } else {
                        Button("Submit") {
                            Task {
                                await vm.submitTest()
                            }
                        }
                        .disabled(vm.selectedAnswers.count != vm.questions.count)
                    }
                }
                .padding()
            }
        }
        .task {
            await vm.loadQuestions()
        }
    }
}

struct QuestionView: View {
    let question: PlacementTestQuestion
    let selectedAnswer: String?
    let onSelectAnswer: (String) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(question.question)
                .font(.headline)
            
            ForEach(question.options, id: \.self) { option in
                Button(action: {
                    onSelectAnswer(option)
                }) {
                    HStack {
                        Text(option)
                        Spacer()
                        if selectedAnswer == option {
                            Image(systemName: "checkmark.circle.fill")
                        }
                    }
                    .padding()
                    .background(selectedAnswer == option ? Color.blue.opacity(0.2) : Color.gray.opacity(0.1))
                    .cornerRadius(10)
                }
                .buttonStyle(.plain)
            }
        }
        .padding()
    }
}
```

---

## Phase 6: Main App Screens

### Task 6.1: Vocabulary ViewModel
```swift
// ViewModels/VocabularyViewModel.swift
@MainActor
class VocabularyViewModel: ObservableObject {
    @Published var currentVocab: Vocabulary?
    @Published var progress: UserProgress?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    func loadDailyWord() async {
        isLoading = true
        
        do {
            let response: DailyWordResponse = try await APIService.shared.request(
                endpoint: APIConstants.vocabDaily,
                requiresAuth: true
            )
            currentVocab = response.vocabulary
            progress = response.progress
            
            // Save to UserDefaults for widget
            saveVocabForWidget(response.vocabulary)
        } catch {
            errorMessage = "Failed to load word: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func skipWord() async {
        guard let vocab = currentVocab else { return }
        isLoading = true
        
        do {
            let endpoint = String(format: APIConstants.vocabSkip, vocab.id)
            let response: DailyWordResponse = try await APIService.shared.request(
                endpoint: endpoint,
                method: "POST",
                requiresAuth: true
            )
            currentVocab = response.vocabulary
            progress = response.progress
            
            // Update widget
            saveVocabForWidget(response.vocabulary)
            WidgetCenter.shared.reloadAllTimelines()
        } catch {
            errorMessage = "Failed to skip word: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    private func saveVocabForWidget(_ vocab: Vocabulary) {
        let defaults = UserDefaults(suiteName: AppGroupConstants.groupIdentifier)
        
        if let encoded = try? JSONEncoder().encode(vocab) {
            defaults?.set(encoded, forKey: AppGroupConstants.widgetVocabKey)
        }
    }
}
```

### Task 6.2: Home View
```swift
// Views/Home/HomeView.swift
struct HomeView: View {
    @StateObject private var vm = VocabularyViewModel()
    @EnvironmentObject var authVM: AuthViewModel
    
    var body: some View {
        NavigationView {
            VStack {
                if vm.isLoading {
                    ProgressView()
                } else if let vocab = vm.currentVocab {
                    VStack(spacing: 30) {
                        // Progress indicator
                        if let progress = vm.progress {
                            ProgressBar(progress: progress)
                        }
                        
                        // Vocabulary card
                        VocabularyCard(vocab: vocab)
                        
                        // Action buttons
                        HStack(spacing: 20) {
                            NavigationLink(destination: WordDetailView(vocab: vocab)) {
                                Text("View Details")
                                    .padding()
                                    .frame(maxWidth: .infinity)
                                    .background(Color.blue)
                                    .foregroundColor(.white)
                                    .cornerRadius(10)
                            }
                            
                            Button(action: {
                                Task {
                                    await vm.skipWord()
                                }
                            }) {
                                Text("I Know This")
                                    .padding()
                                    .frame(maxWidth: .infinity)
                                    .background(Color.green)
                                    .foregroundColor(.white)
                                    .cornerRadius(10)
                            }
                        }
                        
                        Spacer()
                    }
                    .padding()
                } else {
                    Text("No vocabulary available")
                }
            }
            .navigationTitle("Today's Word")
            .task {
                await vm.loadDailyWord()
            }
        }
    }
}

struct VocabularyCard: View {
    let vocab: Vocabulary
    
    var body: some View {
        VStack(spacing: 15) {
            Text(vocab.word)
                .font(.system(size: 48))
                .fontWeight(.bold)
            
            Text(vocab.reading)
                .font(.title2)
                .foregroundColor(.secondary)
            
            Text(vocab.shortMeaning)
                .font(.title3)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.blue.opacity(0.1))
        .cornerRadius(15)
    }
}

struct ProgressBar: View {
    let progress: UserProgress
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Day \(progress.currentVocabIndex + 1)/\(progress.totalWordsInLevel)")
                Spacer()
                Text(progress.currentLevel)
                    .fontWeight(.bold)
            }
            .font(.caption)
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(height: 8)
                        .cornerRadius(4)
                    
                    Rectangle()
                        .fill(Color.blue)
                        .frame(width: geometry.size.width * progressPercentage, height: 8)
                        .cornerRadius(4)
                }
            }
            .frame(height: 8)
            
            HStack {
                Text("🔥 \(progress.streakDays) day streak")
                Spacer()
                Text("\(progress.wordsLearned) words learned")
            }
            .font(.caption2)
            .foregroundColor(.secondary)
        }
    }
    
    private var progressPercentage: CGFloat {
        CGFloat(progress.currentVocabIndex) / CGFloat(progress.totalWordsInLevel)
    }
}
```

### Task 6.3: Word Detail View
```swift
// Views/Home/WordDetailView.swift
struct WordDetailView: View {
    let vocab: Vocabulary
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 25) {
                // Main word
                VStack(spacing: 10) {
                    Text(vocab.word)
                        .font(.system(size: 56))
                        .fontWeight(.bold)
                    
                    Text(vocab.reading)
                        .font(.title)
                        .foregroundColor(.secondary)
                    
                    Text(vocab.shortMeaning)
                        .font(.title2)
                }
                .frame(maxWidth: .infinity)
                .padding(.bottom, 20)
                
                Divider()
                
                // Detailed explanation
                VStack(alignment: .leading, spacing: 10) {
                    Text("Explanation")
                        .font(.headline)
                    
                    Text(vocab.detailedExplanation)
                        .font(.body)
                }
                
                Divider()
                
                // Example sentences
                VStack(alignment: .leading, spacing: 10) {
                    Text("Examples")
                        .font(.headline)
                    
                    ForEach(vocab.exampleSentences, id: \.self) { example in
                        HStack(alignment: .top) {
                            Text("•")
                            Text(example)
                        }
                        .padding(.vertical, 4)
                    }
                }
                
                // Usage notes (if available)
                if let notes = vocab.usageNotes, !notes.isEmpty {
                    Divider()
                    
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Usage Notes")
                            .font(.headline)
                        
                        Text(notes)
                            .font(.body)
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Word Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}
```

### Task 6.4: Progress View
```swift
// Views/Progress/ProgressView.swift
struct ProgressView: View {
    @StateObject private var vm = ProgressViewModel()
    
    var body: some View {
        NavigationView {
            ScrollView {
                if vm.isLoading {
                    ProgressView()
                } else if let progress = vm.progress {
                    VStack(spacing: 25) {
                        // Streak card
                        StatCard(
                            title: "Current Streak",
                            value: "\(progress.streakDays)",
                            subtitle: "days",
                            icon: "flame.fill",
                            color: .orange
                        )
                        
                        // Words learned
                        StatCard(
                            title: "Words Learned",
                            value: "\(progress.wordsLearned)",
                            subtitle: "total",
                            icon: "book.fill",
                            color: .blue
                        )
                        
                        // Current level
                        StatCard(
                            title: "Current Level",
                            value: progress.currentLevel,
                            subtitle: "JLPT",
                            icon: "star.fill",
                            color: .green
                        )
                        
                        // Progress in level
                        VStack(alignment: .leading) {
                            Text("Level Progress")
                                .font(.headline)
                            
                            Text("\(progress.currentVocabIndex)/\(progress.totalWordsInLevel) words")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            ProgressView(value: Double(progress.currentVocabIndex), total: Double(progress.totalWordsInLevel))
                                .tint(.blue)
                        }
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(15)
                    }
                    .padding()
                }
            }
            .navigationTitle("Progress")
            .task {
                await vm.loadProgress()
            }
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let subtitle: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.largeTitle)
                .foregroundColor(color)
            
            Spacer()
            
            VStack(alignment: .trailing) {
                Text(value)
                    .font(.title)
                    .fontWeight(.bold)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(color.opacity(0.1))
        .cornerRadius(15)
    }
}
```

### Task 6.5: Settings View
```swift
// Views/Settings/SettingsView.swift
struct SettingsView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @State private var selectedLevel = "N4"
    
    var body: some View {
        NavigationView {
            Form {
                Section("Account") {
                    if let user = authVM.currentUser {
                        Text("Email: \(user.email)")
                    }
                }
                
                Section("Learning") {
                    Picker("JLPT Level", selection: $selectedLevel) {
                        Text("N5").tag("N5")
                        Text("N4").tag("N4")
                        Text("N3").tag("N3")
                        Text("N2").tag("N2")
                        Text("N1").tag("N1")
                    }
                }
                
                Section {
                    Button("Logout", role: .destructive) {
                        authVM.logout()
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}
```

---

## Phase 7: Widget Implementation

### Task 7.1: App Groups Configuration
1. In Xcode, select main app target
2. Signing & Capabilities → + Capability → App Groups
3. Add group: `group.com.erwin.kotoba`
4. Repeat for widget target

### Task 7.2: Widget Timeline Provider
```swift
// KotobaWidget/KotobaWidget.swift
import WidgetKit
import SwiftUI

struct VocabEntry: TimelineEntry {
    let date: Date
    let vocab: Vocabulary?
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> VocabEntry {
        VocabEntry(date: Date(), vocab: sampleVocab)
    }
    
    func getSnapshot(in context: Context, completion: @escaping (VocabEntry) -> Void) {
        let entry = VocabEntry(date: Date(), vocab: loadVocabFromUserDefaults())
        completion(entry)
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<VocabEntry>) -> Void) {
        let currentDate = Date()
        let vocab = loadVocabFromUserDefaults()
        
        // Create entry for now
        let entry = VocabEntry(date: currentDate, vocab: vocab)
        
        // Schedule next update at midnight
        let midnight = Calendar.current.startOfDay(for: currentDate.addingTimeInterval(86400))
        
        let timeline = Timeline(entries: [entry], policy: .after(midnight))
        completion(timeline)
    }
    
    private func loadVocabFromUserDefaults() -> Vocabulary? {
        let defaults = UserDefaults(suiteName: AppGroupConstants.groupIdentifier)
        
        guard let data = defaults?.data(forKey: AppGroupConstants.widgetVocabKey),
              let vocab = try? JSONDecoder().decode(Vocabulary.self, from: data) else {
            return nil
        }
        
        return vocab
    }
    
    private var sampleVocab: Vocabulary {
        Vocabulary(
            id: "sample",
            word: "諦める",
            reading: "あきらめる",
            shortMeaning: "to give up",
            detailedExplanation: "",
            exampleSentences: [],
            usageNotes: nil,
            jlptLevel: "N4",
            indexPosition: 0,
            createdAt: Date()
        )
    }
}
```

### Task 7.3: Widget View
```swift
// KotobaWidget/KotobaWidget.swift (continued)
struct KotobaWidgetEntryView: View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) var family
    
    var body: some View {
        if let vocab = entry.vocab {
            switch family {
            case .systemSmall:
                SmallWidgetView(vocab: vocab)
            case .systemMedium:
                MediumWidgetView(vocab: vocab)
            default:
                SmallWidgetView(vocab: vocab)
            }
        } else {
            Text("No word available")
                .font(.caption)
        }
    }
}

struct SmallWidgetView: View {
    let vocab: Vocabulary
    
    var body: some View {
        VStack(spacing: 8) {
            Text(vocab.word)
                .font(.title)
                .fontWeight(.bold)
                .minimumScaleFactor(0.5)
                .lineLimit(1)
            
            Text(vocab.reading)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(vocab.shortMeaning)
                .font(.footnote)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .padding()
        .widgetURL(URL(string: "kotoba://word/\(vocab.id)")!)
    }
}

struct MediumWidgetView: View {
    let vocab: Vocabulary
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                Text(vocab.word)
                    .font(.title)
                    .fontWeight(.bold)
                
                Text(vocab.reading)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Text(vocab.shortMeaning)
                    .font(.body)
                
                Text("Tap for details")
                    .font(.caption2)
                    .foregroundColor(.blue)
            }
            
            Spacer()
            
            VStack {
                Spacer()
                Text(vocab.jlptLevel)
                    .font(.caption)
                    .padding(6)
                    .background(Color.blue.opacity(0.2))
                    .cornerRadius(6)
            }
        }
        .padding()
        .widgetURL(URL(string: "kotoba://word/\(vocab.id)")!)
    }
}

@main
struct KotobaWidget: Widget {
    let kind: String = "KotobaWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            KotobaWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Daily Vocabulary")
        .description("See your daily Japanese vocabulary word")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
```

### Task 7.4: Deep Linking
```swift
// KotobaApp.swift
@main
struct KotobaApp: App {
    @StateObject private var authVM = AuthViewModel()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authVM)
                .onOpenURL { url in
                    handleDeepLink(url)
                }
        }
    }
    
    private func handleDeepLink(_ url: URL) {
        guard url.scheme == "kotoba" else { return }
        
        // Handle widget tap: kotoba://word/{id}
        if url.host == "word" {
            // Navigate to word detail
            // This requires NavigationStack coordination
            print("Deep link to word: \(url.lastPathComponent)")
        }
    }
}
```

---

## Phase 8: App Flow & Navigation

### Task 8.1: Content View (Root)
```swift
// ContentView.swift
struct ContentView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @State private var selectedTab = 0
    @State private var showPlacementTest = false
    
    var body: some View {
        Group {
            if !authVM.isAuthenticated {
                LoginView()
            } else if shouldShowPlacementTest {
                PlacementTestView()
                    .onDisappear {
                        showPlacementTest = false
                    }
            } else {
                MainTabView(selectedTab: $selectedTab)
            }
        }
    }
    
    private var shouldShowPlacementTest: Bool {
        // Check if user has completed placement test
        // This could be tracked in user model or UserDefaults
        return false  // Placeholder
    }
}

struct MainTabView: View {
    @Binding var selectedTab: Int
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Today", systemImage: "house.fill")
                }
                .tag(0)
            
            ProgressView()
                .tabItem {
                    Label("Progress", systemImage: "chart.bar.fill")
                }
                .tag(1)
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
                .tag(2)
        }
    }
}
```

---

## Phase 9: Testing & Polish

### Task 9.1: Testing Checklist
Test the following flows:

**Authentication:**
- [ ] User can register with email/password
- [ ] User can login
- [ ] Token is stored securely in Keychain
- [ ] User stays logged in after app restart
- [ ] User can logout

**Placement Test:**
- [ ] Questions load correctly
- [ ] User can select answers
- [ ] User can navigate between questions
- [ ] Test submission works
- [ ] Assigned level is correct

**Daily Word:**
- [ ] Daily word loads on home screen
- [ ] Word detail view shows all information
- [ ] Skip word functionality works
- [ ] Progress updates after skip

**Widget:**
- [ ] Widget displays current word
- [ ] Widget updates when user skips word
- [ ] Widget deep link opens app
- [ ] Widget works offline with cached data

**Progress:**
- [ ] Progress screen shows correct statistics
- [ ] Streak calculation is correct

**Settings:**
- [ ] Level change works
- [ ] Logout works

### Task 9.2: UI/UX Polish
- [ ] Consistent color scheme
- [ ] Loading states on all async operations
- [ ] Error messages are user-friendly
- [ ] Smooth transitions between screens
- [ ] Japanese text renders correctly
- [ ] Dark mode support
- [ ] Haptic feedback on button taps (optional)

### Task 9.3: Performance
- [ ] App launches quickly (<2 seconds)
- [ ] API calls have reasonable timeouts
- [ ] Images/assets are optimized
- [ ] Memory usage is reasonable
- [ ] No memory leaks

---

## Phase 10: App Store Preparation

### Task 10.1: App Icons
Create app icons in all required sizes:
- 1024x1024 (App Store)
- 180x180, 167x167, 152x152, 120x120, 76x76, etc.

Use SF Symbols or custom icon representing Japanese learning.

### Task 10.2: Screenshots
Prepare screenshots for:
- 6.7" display (iPhone 14 Pro Max)
- 5.5" display (iPhone 8 Plus)

Include:
1. Home screen with daily word
2. Word detail view
3. Progress screen
4. Widget on home screen

### Task 10.3: App Store Listing
**Title:** Kotoba - Japanese Vocabulary

**Subtitle:** Daily words with smart widgets

**Description:**
```
Master Japanese vocabulary effortlessly with Kotoba!

🎯 SMART LEARNING
• Daily vocabulary words matched to your JLPT level
• Deep explanations beyond simple translation
• Example sentences for real-world context

📱 WIDGET MAGIC
• See your word on your home screen all day
• No need to open the app - learn passively
• Builds retention through repeated exposure

✨ PERSONALIZED
• Placement test determines your starting level
• Skip words you already know
• Track your progress and streaks

Perfect for Japanese learners at any level (N5-N1).

Start learning smarter, not harder.
```

**Keywords:**
Japanese, vocabulary, JLPT, study, learning, widget, language, kanji

**Privacy Policy:**
Create simple privacy policy (required).

### Task 10.4: TestFlight
1. Archive app in Xcode
2. Upload to App Store Connect
3. Set up TestFlight beta
4. Invite test users
5. Gather feedback
6. Fix critical bugs

---

## Success Criteria

iOS app is "deploy-ready" when:
- ✅ All core flows work end-to-end
- ✅ Widget displays and updates correctly
- ✅ Deep linking from widget works
- ✅ No critical bugs or crashes
- ✅ UI is polished and consistent
- ✅ App passes TestFlight review
- ✅ Ready for App Store submission

---

## Post-MVP Improvements

1. **Enhanced Widget:**
   - Multiple widget sizes
   - Widget customization options
   - Interactive widgets (iOS 17+)

2. **Learning Features:**
   - Spaced repetition review mode
   - Vocabulary quiz mode
   - Audio pronunciation

3. **UX Improvements:**
   - Haptic feedback
   - Animations and transitions
   - Custom fonts for Japanese text
   - Advanced dark mode theming

4. **Notifications:**
   - Daily reminder to check word
   - Streak milestone celebrations

---

## Development Tips

1. **Test on real device:** Widgets behave differently on simulator
2. **Use App Groups:** Required for widget data sharing
3. **Handle offline gracefully:** Cache last word for widget
4. **Keep widget simple:** Complex views drain battery
5. **Test widget updates:** Ensure timeline refreshes work
6. **Deep link testing:** Test all URL schemes thoroughly

Let's build Kotoba for iOS! 📱🇯🇵