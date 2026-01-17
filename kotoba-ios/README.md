# Kotoba iOS App

Japanese vocabulary learning app with home screen widget integration.

## Project Structure

```
kotoba-ios/
├── Kotoba/                      # Main iOS app
│   ├── Models/                  # Data models
│   │   ├── User.swift
│   │   ├── Vocabulary.swift
│   │   ├── Progress.swift
│   │   └── APIResponses.swift
│   ├── Services/                # Networking and services
│   │   ├── APIService.swift
│   │   ├── AuthService.swift
│   │   └── KeychainService.swift
│   ├── ViewModels/              # Business logic
│   │   ├── AuthViewModel.swift
│   │   ├── VocabularyViewModel.swift
│   │   ├── ProgressViewModel.swift
│   │   └── PlacementTestViewModel.swift
│   ├── Views/                   # UI components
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
│   ├── Utilities/
│   │   └── Constants.swift
│   ├── KotobaApp.swift         # App entry point
│   └── ContentView.swift       # Main navigation
├── KotobaWidget/               # Home screen widget
│   ├── KotobaWidget.swift
│   └── Info.plist
└── KotobaTests/                # Unit tests

```

## Setup Instructions

### 1. Open in Xcode

Since this project was created without the Xcode IDE, you need to create an Xcode project:

1. Open Xcode
2. Create a new project: File → New → Project
3. Choose "App" template
4. Configuration:
   - Product Name: **Kotoba**
   - Team: Your Apple Developer account
   - Organization Identifier: `com.erwin`
   - Bundle Identifier: `com.erwin.kotoba`
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Minimum Deployment: **iOS 16.0**

5. Save the project in this directory (`kotoba-ios/`)

6. Delete the default files Xcode creates and import all the Swift files from the existing structure

### 2. Add Widget Extension

1. File → New → Target
2. Choose "Widget Extension"
3. Product Name: **KotobaWidget**
4. Include Configuration Intent: **No**
5. Activate scheme when prompted

### 3. Configure Capabilities

**Main App Target:**
1. Select the Kotoba target
2. Signing & Capabilities tab
3. Click "+ Capability"
4. Add "App Groups"
5. Enable: `group.com.erwin.kotoba`

**Widget Target:**
1. Select the KotobaWidget target
2. Repeat the same App Groups configuration

### 4. Configure URL Scheme (Deep Linking)

1. Select Kotoba target
2. Info tab
3. URL Types → Add new URL type
   - Identifier: `kotoba`
   - URL Schemes: `kotoba`

### 5. Update API Constants

Edit `Kotoba/Utilities/Constants.swift` to point to your backend:

```swift
#if DEBUG
static let baseURL = "http://localhost:8080/api"  // Your local backend
#else
static let baseURL = "https://your-production-api.com/api"  // Production backend
#endif
```

### 6. Build and Run

1. Select a simulator or connected device
2. Choose the Kotoba scheme
3. Press Cmd+R to build and run

## Features Implemented

### ✅ Phase 1: Foundation
- Project structure
- Data models (User, Vocabulary, Progress)
- Networking layer with async/await
- Keychain for secure token storage

### ✅ Phase 2: Authentication
- Login/Register views
- AuthViewModel with state management
- JWT token handling

### ✅ Phase 3: Placement Test
- PlacementTestViewModel
- Multi-question test interface
- Result display

### ✅ Phase 4: Main Features
- Daily vocabulary display
- Word detail view with examples
- Skip word functionality
- Progress tracking
- Settings view

### ✅ Phase 5: Widget
- Home screen widget (small & medium)
- Timeline provider with midnight updates
- Deep linking from widget to app
- Shared data via App Groups

## Architecture

- **MVVM Pattern**: ViewModels handle business logic, Views are purely presentational
- **Async/Await**: Modern Swift concurrency for network calls
- **ObservableObject**: SwiftUI state management
- **Keychain**: Secure token storage
- **UserDefaults (App Groups)**: Widget data sharing

## API Integration

The app expects the following API endpoints:

- `POST /auth/register` - User registration
- `POST /auth/login` - User login
- `GET /auth/me` - Get current user
- `GET /vocab/daily` - Get daily vocabulary word
- `POST /vocab/{id}/skip` - Skip a word
- `GET /progress` - Get user progress
- `GET /placement-test` - Get test questions
- `POST /placement-test/submit` - Submit test answers

## Widget Implementation

The widget:
- Updates daily at midnight
- Shows current vocabulary word
- Supports small and medium sizes
- Deep links to app on tap
- Works offline with cached data

## Next Steps

1. **Create Xcode Project**: Follow setup instructions above
2. **Connect to Backend**: Ensure kotoba-api is running
3. **Test Authentication**: Register a user and login
4. **Test Widget**: Add widget to home screen
5. **Testing**: Run through all flows
6. **App Store Prep**: Icons, screenshots, metadata

## Development Notes

- Built with SwiftUI and WidgetKit
- Minimum iOS 16.0
- Uses modern Swift concurrency (async/await)
- Follows Apple's Human Interface Guidelines
- Ready for TestFlight deployment

## Support

See `daily-kotoba-prompt.md` and `project-context.md` for full project details.
