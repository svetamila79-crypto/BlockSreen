# BlockScreen — Development Plan

## Phase 1: Project Foundation

### Objectives
- Establish a clean, modular codebase
- Create a basic SwiftUI dashboard
- Verify build and project configuration
- Document API research and architecture

### Tasks

#### 1.1 Project Structure
- [x] Create `docs/` directory
- [x] Create `docs/AppleAPIResearch.md`
- [x] Create `docs/Architecture.md`
- [ ] Create domain layer directories
- [ ] Create feature directories

#### 1.2 Rename and Reorganize
- [ ] Rename `MyApp` app structure for clarity
- [ ] Move `MyApp.swift` to `App/BlockScreenApp.swift`
- [ ] Move `ContentView.swift` to `Features/Dashboard/DashboardView.swift`

#### 1.3 Core Models
- [ ] Define `FocusSession` model
- [ ] Define `FocusSchedule` model
- [ ] Define `AppIdentifier` model
- [ ] Add `Identifiable` conformance

#### 1.4 Service Protocols
- [ ] Create protocol definitions in `Domain/Protocols/`
- [ ] Define `ScreenTimeAuthorizationService`
- [ ] Define `AppBlockingService`
- [ ] Define `FocusSessionService`
- [ ] Define `FocusScheduleService`
- [ ] Define `AssistantService`
- [ ] Define `UserPreferencesService`
- [ ] Define `FocusHistoryService`

#### 1.5 Persistence Foundation
- [ ] Research SwiftData vs Core Data requirements
- [ ] Create `PersistenceService` protocol
- [ ] Set up SwiftData models

#### 1.6 Dashboard UI
- [ ] Create `DashboardView` with:
  - Current focus status indicator
  - "Start Focus" button
  - Remaining session time display
  - Current focus goal
  - Selected blocked applications list
  - Upcoming scheduled sessions
  - Quick access to AI assistant
- [ ] Implement navigation to other screens
- [ ] Add basic styling and layout

#### 1.7 Build Verification
- [ ] Run `xcodebuild` to verify no compilation errors
- [ ] Run on iOS Simulator
- [ ] Verify SwiftUI preview rendering
- [ ] Document build configuration

#### 1.8 Documentation
- [ ] Create `docs/Progress.md`
- [ ] Update `README.md` with project overview
- [ ] Document any manual configuration steps
- [ ] Record Phase 1 completion status

### Success Criteria
- ✅ Project builds successfully
- ✅ App runs on iOS Simulator without crashes
- ✅ Dashboard view displays placeholder content
- ✅ All core protocols defined
- ✅ Documentation complete and accurate

### Estimated Duration
- 2-3 hours

---

## Phase 2: Screen Time Authorization and Blocking

### Objectives
- Implement FamilyControls authorization flow
- Create app selection UI using Apple's provided picker
- Implement basic blocking and unblocking
- Test on physical device if possible

### Tasks

#### 2.1 Capabilities and Entitlements
- [ ] Add `FamilyControls` framework to build
- [ ] Add required entitlements to Info.plist
- [ ] Research and document required signing configuration
- [ ] Add `com.apple.developer.family-controls` capability

#### 2.2 ScreenTimeAuthorizationService Implementation
- [ ] Create concrete implementation
- [ ] Request FamilyControls authorization
- [ ] Handle authorization state
- [ ] Implement revocation
- [ ] Add error handling

#### 2.3 AppBlockingService Implementation
- [ ] Import `ManagedSettings`
- [ ] Implement `blockApplications()`
- [ ] Implement `unblockApplications()`
- [ ] Implement `areApplicationsBlocked()`
- [ ] Handle ManagedSettingsStore state

#### 2.4 Application Selection UI
- [ ] Create `AppSelectionView`
- [ ] Integrate `AppPicker` from FamilyControls
- [ ] Display selected applications
- [ ] Save selected app groups
- [ ] Implement edit and delete operations

#### 2.5 Settings Screen
- [ ] Create `SettingsView`
- [ ] Display authorization status
- [ ] Provide "Request Authorization" button
- [ ] Add "Revoke Authorization" option
- [ ] Display saved app groups

#### 2.6 Manual Fallback
- [ ] Design fallback UI for when authorization is denied
- [ ] Provide informative messaging
- [ ] Link to system settings

#### 2.7 Testing
- [ ] Test authorization flow on simulator
- [ ] Test on physical device (required for FamilyControls)
- [ ] Verify app blocking persists
- [ ] Test authorization revocation

### Success Criteria
- ✅ User can authorize application
- ✅ App selection UI functional
- ✅ Applications can be blocked and unblocked
- ✅ Authorization state persists
- ✅ Physical device testing completed

### Manual Configuration Required
- Apple Developer account with FamilyControls entitlement request
- Signing certificate and provisioning profile for iOS device
- Physical iPhone for testing (entitlement restricted to real devices)

### Estimated Duration
- 4-5 hours

---

## Phase 3: Focus Sessions

### Objectives
- Implement focus session lifecycle management
- Add countdown timer and session tracking
- Implement state persistence and recovery
- Support temporary breaks

### Tasks

#### 3.1 FocusSessionService Implementation
- [ ] Create session state machine
- [ ] Implement `startSession()`
- [ ] Implement `endSession()`
- [ ] Implement `pauseSession()` and `resumeSession()`
- [ ] Handle session timeout and automatic expiration
- [ ] Implement state recovery after app termination

#### 3.2 Focus Session Countdown
- [ ] Create `FocusCountdownView`
- [ ] Display remaining time
- [ ] Implement timer using `Timer` or `AsyncSequence`
- [ ] Update UI in real-time
- [ ] Handle pause/resume

#### 3.3 Temporary Breaks
- [ ] Allow requesting a break during active session
- [ ] Temporarily remove blocking
- [ ] Re-apply blocking after break duration
- [ ] Display break countdown

#### 3.4 Session Persistence
- [ ] Save session state to SwiftData
- [ ] Recover session on app launch
- [ ] Handle incomplete sessions gracefully
- [ ] Clean up completed sessions

#### 3.5 Notifications
- [ ] Import `UserNotifications`
- [ ] Request notification permission
- [ ] Send notification when session starts
- [ ] Send notification when session ends
- [ ] Send break reminders

#### 3.6 Testing
- [ ] Test session creation and state transitions
- [ ] Test countdown accuracy
- [ ] Test break functionality
- [ ] Test state recovery after force-quit

### Success Criteria
- ✅ Focus session creates and displays countdown
- ✅ Timer accuracy verified
- ✅ Session state persists and recovers
- ✅ Breaks work correctly
- ✅ Blocking persists during session

### Estimated Duration
- 3-4 hours

---

## Phase 4: Scheduling and Extensions

### Objectives
- Implement one-time and recurring focus schedules
- Configure required extensions for persistent enforcement
- Customize blocking screens with personalized messages

### Tasks

#### 4.1 FocusScheduleService Implementation
- [ ] Create schedule models
- [ ] Implement CRUD operations
- [ ] Support one-time schedules
- [ ] Support recurring schedules (daily, weekdays, custom)
- [ ] Persist schedules to SwiftData

#### 4.2 Schedule UI
- [ ] Create `SchedulesView` listing all schedules
- [ ] Create `CreateScheduleView` with form
- [ ] Implement weekday picker for recurring schedules
- [ ] Add enable/disable toggle
- [ ] Implement edit and delete

#### 4.3 Schedule Execution
- [ ] Trigger focus sessions at scheduled times
- [ ] Handle missed schedules
- [ ] Update UI when schedule fires
- [ ] Log schedule executions

#### 4.4 Device Activity Monitor Extension
- [ ] Create extension target
- [ ] Implement DeviceActivityMonitor subclass
- [ ] Monitor focus session time
- [ ] Coordinate with main app via App Groups
- [ ] Handle extension lifecycle

#### 4.5 Shield Configuration Extension
- [ ] Create extension target
- [ ] Implement ShieldConfigurationProvider
- [ ] Customize shield appearance
- [ ] Display focus goal and remaining time
- [ ] Add "Request Break" action

#### 4.6 Communication Between Targets
- [ ] Set up App Groups
- [ ] Implement shared container for state
- [ ] Synchronize focus session state
- [ ] Handle background updates

#### 4.7 Testing
- [ ] Test schedule creation and persistence
- [ ] Test schedule trigger timing
- [ ] Test extension communication
- [ ] Verify shield displays on blocked apps

### Success Criteria
- ✅ Schedules create and persist
- ✅ Schedules execute at correct times
- ✅ Extensions communicate with main app
- ✅ Custom shield displays on blocked applications
- ✅ Blocking persists even when main app is closed

### Estimated Duration
- 5-6 hours

---

## Phase 5: AI Agent Integration

### Objectives
- Integrate Foundation Models framework
- Implement conversational assistant
- Create tool calling system
- Build natural language interface

### Tasks

#### 5.1 Foundation Models Research
- [ ] Verify available models on target iOS version
- [ ] Check model availability at runtime
- [ ] Research model capabilities and limitations
- [ ] Document regional availability

#### 5.2 AssistantService Implementation
- [ ] Create service wrapper around Foundation Models
- [ ] Implement model initialization
- [ ] Handle model unavailability gracefully
- [ ] Implement prompt engineering for tool calling
- [ ] Add context management

#### 5.3 Agent Tools Definition
- [ ] Define tool structures
- [ ] Implement `startFocusSession` tool
- [ ] Implement `endFocusSession` tool
- [ ] Implement `scheduleFocusSession` tool
- [ ] Implement `createRecurringSchedule` tool
- [ ] Implement `requestTemporaryBreak` tool
- [ ] Implement `getFocusStatus` tool
- [ ] Implement `getFocusHistory` tool
- [ ] Implement `updateFocusGoal` tool
- [ ] Implement `getUserPreferences` tool

#### 5.4 Tool Validation and Execution
- [ ] Create validation layer for tool arguments
- [ ] Implement error handling for invalid requests
- [ ] Add confirmation prompts for significant changes
- [ ] Log all tool executions

#### 5.5 Assistant UI
- [ ] Create `AssistantView` with chat interface
- [ ] Display user messages
- [ ] Display assistant responses
- [ ] Show suggested commands
- [ ] Display conversation history
- [ ] Add text input field
- [ ] Add send button

#### 5.6 Fallback UI
- [ ] Design manual form-based interface
- [ ] Create fallback for when Foundation Models unavailable
- [ ] Provide same functionality through explicit UI

#### 5.7 Testing
- [ ] Test assistant with various user inputs
- [ ] Test tool validation and execution
- [ ] Test error handling
- [ ] Test fallback functionality

### Success Criteria
- ✅ Assistant processes natural language requests
- ✅ Tools execute correctly with validated arguments
- ✅ Assistant handles unknown requests gracefully
- ✅ Fallback UI functional when models unavailable
- ✅ Confirmation prompts work for significant actions

### Estimated Duration
- 4-5 hours

---

## Phase 6: Additional Functionality

### Objectives
- Implement voice interaction
- Add focus statistics
- Enhance user experience
- Add Siri and Shortcuts integration

### Tasks

#### 6.1 Voice Interaction
- [ ] Import Speech framework
- [ ] Implement SFSpeechRecognizer wrapper
- [ ] Add voice input to assistant
- [ ] Display live transcription
- [ ] Handle speech recognition errors

#### 6.2 Siri and App Intents
- [ ] Create AppIntent for starting focus
- [ ] Support voice command "Start focus session"
- [ ] Integrate with Shortcuts app
- [ ] Test with Siri

#### 6.3 Statistics Screen
- [ ] Create `StatisticsView`
- [ ] Display total focus time (time period)
- [ ] Display completed sessions count
- [ ] Display interrupted sessions count
- [ ] Display break frequency
- [ ] Show daily trends
- [ ] Show weekly trends
- [ ] Display weekly summary

#### 6.4 FocusHistoryService
- [ ] Record all sessions to history
- [ ] Query sessions by date range
- [ ] Calculate statistics
- [ ] Clean up old records

#### 6.5 Notifications Enhancement
- [ ] Send break reminders during long sessions
- [ ] Send session summary on completion
- [ ] Allow notification interaction (dismiss, snooze)
- [ ] Link notifications to relevant screens

#### 6.6 Personalization
- [ ] Add app recommendation based on history
- [ ] Suggest focus durations based on patterns
- [ ] Add motivational messages
- [ ] Customize UI themes

#### 6.7 Testing
- [ ] Test voice recognition accuracy
- [ ] Test Siri integration
- [ ] Verify statistics calculations
- [ ] Test notification interactions

### Success Criteria
- ✅ Voice interaction functional
- ✅ Siri commands work
- ✅ Statistics display correctly
- ✅ Notifications enhance workflow
- ✅ Personalization features work

### Estimated Duration
- 4-5 hours

---

## Phase 7: Distribution and Monetization

### Objectives
- Prepare for App Store submission
- Review requirements and configurations
- Investigate monetization options

### Tasks

#### 7.1 App Store Requirements Review
- [ ] Review App Store Connect guidelines
- [ ] Verify privacy policy compliance
- [ ] Review data handling practices
- [ ] Check all required metadata

#### 7.2 Entitlements and Signing
- [ ] Verify all required capabilities
- [ ] Request necessary Apple approvals (FamilyControls)
- [ ] Configure provisioning profiles
- [ ] Set up Code Signing

#### 7.3 App Metadata
- [ ] Write app description
- [ ] Create app screenshots
- [ ] Write release notes
- [ ] Choose app category

#### 7.4 Testing
- [ ] Run internal tests
- [ ] Prepare for TestFlight
- [ ] Recruit beta testers
- [ ] Collect feedback

#### 7.5 Monetization (Deferred)
- [ ] Research StoreKit subscriptions
- [ ] Design subscription tiers
- [ ] Implement purchase flow
- [ ] Handle subscription lifecycle

#### 7.6 Submission
- [ ] Create app listing on App Store Connect
- [ ] Submit for review
- [ ] Respond to App Store team questions
- [ ] Release to App Store

### Success Criteria
- ✅ App passes App Store review
- ✅ App available on App Store
- ✅ Users can install and use app

### Estimated Duration
- 2-3 hours (review + submission; actual approval time may vary)

---

## Overall Timeline

- **Phase 1:** 2-3 hours
- **Phase 2:** 4-5 hours
- **Phase 3:** 3-4 hours
- **Phase 4:** 5-6 hours
- **Phase 5:** 4-5 hours
- **Phase 6:** 4-5 hours
- **Phase 7:** 2-3 hours

**Total Estimated Development Time:** 24-31 hours

**Note:** Actual time may vary based on:
- Apple approval timelines for entitlements
- Physical device availability for testing
- Unexpected framework limitations
- Changes to specification
