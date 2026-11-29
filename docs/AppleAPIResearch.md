# BlockScreen — Apple API Research

## Environment Verification

- **Xcode Version:** 27.2 (Build 27B52)
- **Swift Version:** 6.4.2
- **Project Configuration:** iOS-focused (supports iphoneos, iphonesimulator, macosx, xros)
- **Minimum Deployment Target:** iOS 15+ (inferred from SwiftUI usage)
- **Swift Version Setting:** 5.0

## Framework Research

### 1. FamilyControls
**Status:** Requires iOS 16.0+

Official Documentation: https://developer.apple.com/documentation/familycontrols

**Key Capabilities:**
- Authorization required via `AuthorizationCenter`
- Access to managed device restrictions
- Support for Screen Time integration
- User requests for temporary unrestricted access
- State recovery across app termination

**Limitations:**
- Requires MDM or Family Controls entitlement approval from Apple
- Cannot directly modify Screen Time settings without authorization
- Subject to iOS background app refresh policies

### 2. ManagedSettings
**Status:** Requires iOS 16.0+

Official Documentation: https://developer.apple.com/documentation/managedsettings

**Key Capabilities:**
- Apply and remove application restrictions
- Block specific applications or website categories
- Manage communication restrictions
- Control app store restrictions

**Limitations:**
- Must work in conjunction with FamilyControls
- Changes may not apply immediately
- Requires Device Activity monitor extension for persistent enforcement

### 3. ManagedSettingsUI
**Status:** Requires iOS 16.4+

Official Documentation: https://developer.apple.com/documentation/managedsettingsui

**Key Capabilities:**
- Customizable shield configuration UI
- Display custom messages on blocked applications
- Request user action on blocked interaction
- Personalized blocking experience

**Limitations:**
- Dependent on Shield Configuration and Shield Action extensions
- Display timing subject to system policies

### 4. DeviceActivity
**Status:** Requires iOS 16.0+

Official Documentation: https://developer.apple.com/documentation/deviceactivity

**Key Capabilities:**
- Schedule device activity restrictions
- Monitor screen time usage
- Track app usage by time intervals
- Trigger actions based on device activity

**Limitations:**
- Requires Device Activity Monitor Extension
- Background monitoring restricted by iOS policies
- Data accuracy depends on extension runtime

### 5. FoundationModels (Apple Intelligence)
**Status:** Available in iOS 18.1+, requires specific hardware (A17 Pro or later)

Official Documentation: https://developer.apple.com/documentation/foundationmodels

**Key Capabilities:**
- On-device language model inference
- Text generation
- Structured output support
- Tool/function calling
- Context management

**Current Limitations:**
- Requires iOS 18.1 or later
- Hardware requirements: A17 Pro or M1 or later
- Model availability must be checked at runtime
- Initial models are limited in capability; availability may vary by region

**Recommendation:** Provide full manual fallback; FoundationModels should enhance, not require, the application.

### 6. AppIntents
**Status:** Requires iOS 16.0+

Official Documentation: https://developer.apple.com/documentation/appintents

**Key Capabilities:**
- Define custom intents for Siri
- Integrate with Shortcuts app
- Support voice commands
- Structured intent parameters

**Current Status for BlockScreen:**
- Can integrate voice-triggered focus sessions
- Requires App Intents entitlement
- Subject to Siri availability

### 7. Speech
**Status:** Requires iOS 10.0+

Official Documentation: https://developer.apple.com/documentation/speech

**Key Capabilities:**
- On-device speech recognition via `SFSpeechRecognizer`
- Real-time transcription
- Language support varies by iOS version and locale

**Limitations:**
- Requires microphone permission
- Some locales may not support all languages
- Transcription accuracy varies

### 8. UserNotifications
**Status:** Requires iOS 10.0+

Official Documentation: https://developer.apple.com/documentation/usernotifications

**Key Capabilities:**
- Schedule local notifications
- Send notifications during focus sessions
- Request user permissions

**Current Status:**
- Fully supported; standard iOS framework
- Notifications will work alongside focus sessions

### 9. SwiftData
**Status:** Requires iOS 17.0+

Official Documentation: https://developer.apple.com/documentation/swiftdata

**Key Capabilities:**
- Native macOS/iOS data persistence
- Automatic model inference
- Relationship management
- Query support

**Limitations:**
- iOS 17.0+ required; older versions need Core Data
- Schema migration requires careful planning

**Recommendation:** Use SwiftData for iOS 17+; fallback to Core Data if supporting older versions.

### 10. StoreKit
**Status:** Requires iOS 15.0+ (StoreKit 2)

Official Documentation: https://developer.apple.com/documentation/storekit

**Key Capabilities:**
- In-app purchases
- Subscription management
- Product fetching
- Transaction validation

**Current Status for Phase 1:**
- Defer until Phase 7 (Distribution)
- Core application must work without subscriptions

## Architecture Decisions

### Authorization Flow
1. App launches
2. Check FamilyControls authorization via `AuthorizationCenter.requestAuthorization()`
3. If denied, provide informative UI and manual fallback
4. If granted, enable Screen Time features

### Persistence Strategy
- Use SwiftData for iOS 17+ environments
- Plan for Core Data fallback if supporting iOS 16
- Store focus sessions, schedules, and preferences locally
- Do not transmit data externally (Phase 1)

### AI Integration Strategy
- Attempt to initialize Foundation Models at startup
- Provide full manual interface if unavailable
- Use on-device inference exclusively
- Fallback to rule-based assistant if models unavailable

### Extension Strategy (Deferred to Phase 4)
- Determine if Device Activity Monitor Extension required for persistence
- Determine if Shield Configuration Extension needed for custom blocking screens
- Avoid unnecessary extension complexity initially

## Known Limitations

1. **Phone Pickup Detection:** No public API available. Alternative: Use app launch events and DeviceActivity reports.
2. **Shield Customization:** Limited to predefined message formats; real-time dynamic content may be restricted.
3. **Background Persistence:** Requires extension target; main app alone may not persist restrictions after termination.
4. **Foundation Models Availability:** Regional and hardware-dependent; always provide fallback.
5. **Screen Time Authorization:** Requires explicit user approval; cannot be bypassed programmatically.

## Next Steps

1. Confirm minimum iOS deployment target
2. Add Framework availability checks to build
3. Begin Phase 2 with FamilyControls integration
4. Research required entitlements and signing configuration
