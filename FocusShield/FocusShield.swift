import DeviceActivity
import ManagedSettings
import Foundation

enum FocusShield {
    static func activity(for id: UUID) -> DeviceActivityName {
        DeviceActivityName("focus." + id.uuidString)
    }

    // A delayed callback for an older session can only remove that session's shields.
    static func clear(_ activity: DeviceActivityName) {
        guard activity.rawValue.hasPrefix("focus."),
              UUID(uuidString: String(activity.rawValue.dropFirst(6))) != nil else { return }
        ManagedSettingsStore.deleteStores([.init(activity.rawValue)])
    }
}
