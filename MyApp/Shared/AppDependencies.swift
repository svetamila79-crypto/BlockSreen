import Foundation

struct AppDependencies {
    let screenTimeAuthService: ScreenTimeAuthorizationService
    let appBlockingService: AppBlockingService
    let focusSessionService: FocusSessionService
    let focusScheduleService: FocusScheduleService
    let assistantService: AssistantService
    let userPreferencesService: UserPreferencesService
    let focusHistoryService: FocusHistoryService
    
    init(
        screenTimeAuthService: ScreenTimeAuthorizationService,
        appBlockingService: AppBlockingService,
        focusSessionService: FocusSessionService,
        focusScheduleService: FocusScheduleService,
        assistantService: AssistantService,
        userPreferencesService: UserPreferencesService,
        focusHistoryService: FocusHistoryService
    ) {
        self.screenTimeAuthService = screenTimeAuthService
        self.appBlockingService = appBlockingService
        self.focusSessionService = focusSessionService
        self.focusScheduleService = focusScheduleService
        self.assistantService = assistantService
        self.userPreferencesService = userPreferencesService
        self.focusHistoryService = focusHistoryService
    }
}
