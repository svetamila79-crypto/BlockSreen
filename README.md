# BlockScreen — AI-Powered iPhone Focus Assistant

BlockScreen is a native iOS application that helps users reduce distractions, control screen time, and maintain focus on what matters most. Using Apple's native frameworks and on-device AI, BlockScreen provides an intelligent, voice-enabled focus management system.

## Vision

Unlike traditional screen-blocking apps, BlockScreen offers an agent-like experience where users interact with the application through natural language (and eventually voice commands). Users can say things like:

- "I need to work for the next two hours."
- "Block Facebook and Instagram until 5 PM."
- "Give me a five-minute break."
- "How productive have I been this week?"

## Features

- **Intelligent Focus Sessions** — Start, pause, and manage focus sessions with customizable goals and blocked applications.
- **Smart Scheduling** — Create one-time or recurring focus schedules that automatically manage app restrictions.
- **Natural Language Assistant** — Interact with BlockScreen using conversational language powered by on-device Foundation Models.
- **Customizable Blocking** — Select which applications to block during focus sessions with Apple's supported app picker.
- **Break Management** — Request temporary breaks with automatic blocking re-application.
- **Focus Statistics** — Track your focus trends, completion rates, and productivity patterns.
- **Voice Interaction** (Future) — Trigger focus sessions and manage schedules using voice commands via Siri and Shortcuts.
- **Persistent Blocking** — Blocking persists even when the app is closed through iOS extensions.

## Technology Stack

- **Swift 6.4** with structured concurrency
- **SwiftUI** for user interface
- **SwiftData** for local persistence
- **Foundation Models** for on-device AI (iOS 18.1+)
- **FamilyControls** and **ManagedSettings** for Screen Time integration
- **UserNotifications** for timely reminders

## Project Structure

```
BlockScreen/
├── MyApp/
│   ├── App/                      # Application entry point
│   ├── Features/                 # Feature modules (Dashboard, Assistant, etc.)
│   ├── Domain/                   # Core models, protocols, and services
│   ├── Shared/                   # Shared utilities and helpers
│   └── Resources/                # Assets
├── BlockScreenTests/             # Unit and integration tests
└── docs/
    ├── AppleAPIResearch.md       # Framework research and decisions
    ├── Architecture.md            # System architecture
    ├── DevelopmentPlan.md        # Phased implementation roadmap
    └── Progress.md                # Development status
```

## Getting Started

### Requirements

- **Xcode** 27.2 or later
- **iOS or iPadOS** 27.2 or later for the current Xcode target
- **Swift** 6.0 or later
- Apple Developer account (for FamilyControls entitlement)

### Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/svetamila79-crypto/BlockSreen.git
   cd BlockSreen
   ```

2. Open in Xcode:
   ```bash
   open BlockScreen.xcodeproj
   ```

3. Build and run:
   - Select the iOS Simulator or connected device
   - Press `Cmd+R` to build and run

### Configuration

The dashboard starts a timer using the duration saved in **Settings → Default Focus Duration**. It starts at 25 minutes and can be set to 5–120 minutes in five-minute steps. You can also adjust a single session’s duration or add a goal on the dashboard. The focus timer runs on both iPhone and iPad simulators. To verify it, start a session, close and reopen BlockScreen, and check that the original deadline still applies. **End Session** returns the dashboard to **Ready to begin**.

To test app blocking on a physical iPhone or iPad:

1. Set `BLOCKSCREEN_BUNDLE_ID` to your app’s registered bundle ID and select your development team for both `MyApp` and `FocusMonitor`. Both targets use the Family Controls entitlement.
2. Install the signed app. On the dashboard under **App blocking**, allow Screen Time access, select one app, choose five minutes, and start.
3. Open the selected app and confirm that the system displays a shield. Leave BlockScreen closed, then open the selected app again after the deadline and confirm access returns. Repeat using **End Session** to verify early release.

Apple requires Family Controls distribution approval for the app and its monitor extension before TestFlight or App Store distribution. [Apple’s entitlement instructions](https://developer.apple.com/documentation/familycontrols/requesting-the-family-controls-entitlement)

## Development Phases

The project is built incrementally across 7 phases:

| Phase | Focus | Duration |
|-------|-------|----------|
| 1 | Project foundation, dashboard | 2-3h |
| 2 | Screen Time integration | 4-5h |
| 3 | Focus sessions & timers | 3-4h |
| 4 | Scheduling & extensions | 5-6h |
| 5 | AI agent integration | 4-5h |
| 6 | Voice, stats, polish | 4-5h |
| 7 | App Store release | 2-3h |

**Current status** — Focus sessions support a countdown, relaunch recovery, and early completion. The Screen Time integration requires a signed physical device for end-to-end verification.

See [docs/DevelopmentPlan.md](docs/DevelopmentPlan.md) for detailed roadmap.

## Documentation

- **[AppleAPIResearch.md](docs/AppleAPIResearch.md)** — Research on Apple frameworks (FamilyControls, ManagedSettings, Foundation Models, etc.)
- **[Architecture.md](docs/Architecture.md)** — System architecture, service abstractions, and design patterns
- **[DevelopmentPlan.md](docs/DevelopmentPlan.md)** — Phase-by-phase implementation tasks and success criteria
- **[Progress.md](docs/Progress.md)** — Current development status and next steps

## Privacy & Security

BlockScreen is designed with privacy as a first principle:

- **Local-first** — All user data is stored locally on the device
- **No external services** — No backend servers or cloud dependencies in the initial version
- **Transparent permissions** — Requests only necessary permissions with clear explanations
- **Respects system controls** — Works within Apple's privacy-preserving frameworks and policies

## Contributing

This is an actively developed project. Contributions, bug reports, and suggestions are welcome.

## License

TBD — License to be determined before App Store release.

## Support

For issues, questions, or feature requests, please open an issue on GitHub.

---

**Repository:** https://github.com/svetamila79-crypto/BlockSreen  
**Author:** Developed with Copilot SDK in VS Code
