import DeviceActivity
import FamilyControls
import Foundation
import ManagedSettings

extension FamilyActivitySelection {
    var itemCount: Int {
        applicationTokens.count + categoryTokens.count + webDomainTokens.count
    }
}

extension AuthorizationStatus {
    var grantsBlocking: Bool {
        self == .approved || self == .approvedWithDataAccess
    }
}

protocol SessionShielding {
    func apply(to session: FocusSession, selection: FamilyActivitySelection) throws
    func clear(for id: UUID)
}

struct ScreenTimeBlocking: SessionShielding {
    nonisolated init() {}

    func apply(to session: FocusSession, selection: FamilyActivitySelection) throws {
        guard selection.itemCount > 0 else { return }
        guard selection.applicationTokens.count <= 50, selection.categoryTokens.count <= 50,
              selection.webDomainTokens.count <= 50 else { throw FocusSessionError.tooManyItems }
        guard AuthorizationCenter.shared.authorizationStatus.grantsBlocking else {
            throw FocusSessionError.permissionRequired
        }

        let activity = FocusShield.activity(for: session.id)
        let center = DeviceActivityCenter()
        if center.schedule(for: activity) == nil {
            try center.startMonitoring(activity, during: Self.schedule(for: session))
        }

        let store = ManagedSettingsStore(named: .init(activity.rawValue))
        store.shield.applications = selection.applicationTokens
        store.shield.webDomains = selection.webDomainTokens
        store.shield.applicationCategories = .specific(selection.categoryTokens)
        store.shield.webDomainCategories = .specific(selection.categoryTokens)
        // Installing a schedule can span the deadline when returning from the background.
        if session.endTime <= Date() { clear(for: session.id) }
    }

    func clear(for id: UUID) {
        let activity = FocusShield.activity(for: id)
        FocusShield.clear(activity)
        DeviceActivityCenter().stopMonitoring([activity])
    }

    static func schedule(for session: FocusSession) -> DeviceActivitySchedule {
        // Device Activity requires a 15-minute interval. For shorter sessions, use
        // an already-open interval with the real deadline; shields are applied now.
        let end = Date(timeIntervalSince1970: ceil(session.endTime.timeIntervalSince1970))
        let start = min(session.startTime, end.addingTimeInterval(-15 * 60))
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        let parts: Set<Calendar.Component> = [.calendar, .timeZone, .year, .month, .day, .hour, .minute, .second]
        return DeviceActivitySchedule(
            intervalStart: calendar.dateComponents(parts, from: start),
            intervalEnd: calendar.dateComponents(parts, from: end),
            repeats: false
        )
    }
}
