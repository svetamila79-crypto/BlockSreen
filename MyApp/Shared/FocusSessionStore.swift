import Combine
import FamilyControls
import Foundation

enum FocusSessionError: LocalizedError {
    case alreadyActive, invalidSession, permissionRequired, tooManyItems

    var errorDescription: String? {
        switch self {
        case .alreadyActive: return "A focus session is already running."
        case .invalidSession: return "Enter a focus goal and select a duration."
        case .tooManyItems: return "Choose up to 50 apps, 50 categories, and 50 websites per session."
        case .permissionRequired: return "Allow Screen Time access to block the selected apps."
        }
    }
}

@MainActor
final class FocusSessionStore: ObservableObject, FocusSessionLifecycle {
    @Published private(set) var currentSession: FocusSession?
    @Published var recoveryMessage: String?

    private let defaults: UserDefaults
    private let shields: SessionShielding
    private let now: () -> Date
    private let storageKey = "activeFocusSession"

    init(defaults: UserDefaults = .standard, shields: SessionShielding = ScreenTimeBlocking(),
         now: @escaping () -> Date = Date.init) {
        self.defaults = defaults
        self.shields = shields
        self.now = now
        if let data = defaults.data(forKey: storageKey) {
            do {
                currentSession = try JSONDecoder().decode(FocusSession.self, from: data)
            } catch {
                defaults.removeObject(forKey: storageKey)
                recoveryMessage = "The previous session could not be restored."
            }
        }
        refresh()
    }

    func startSession(_ session: FocusSession) throws {
        expireIfNeeded()
        guard currentSession == nil else { throw FocusSessionError.alreadyActive }
        guard !session.goal.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              session.duration > 0, session.endTime > now() else { throw FocusSessionError.invalidSession }

        var active = session
        active.status = .active
        let data = try JSONEncoder().encode(active)
        // Save first so a relaunch can finish installing the same session's shields.
        defaults.set(data, forKey: storageKey)
        do {
            try applyShields(to: active)
        } catch {
            clearShields(for: active)
            defaults.removeObject(forKey: storageKey)
            throw error
        }
        currentSession = active
    }

    func endSession(_ id: UUID) {
        guard let session = currentSession, session.id == id else { return }
        if session.activitySelection != nil, session.status != .ending {
            // A relaunch during cleanup must release the shields instead of restoring them.
            var ending = session
            ending.status = .ending
            if let marker = try? JSONEncoder().encode(ending) {
                defaults.set(marker, forKey: storageKey)
            }
        }
        clearShields(for: session)
        defaults.removeObject(forKey: storageKey)
        currentSession = nil
    }

    func getCurrentSession() -> FocusSession? { currentSession }

    func expireIfNeeded() {
        if let session = currentSession, session.endTime <= now() {
            endSession(session.id)
        }
    }

    func refresh() {
        expireIfNeeded()
        guard let session = currentSession else { return }
        if session.status == .ending {
            endSession(session.id)
            return
        }
        do {
            try applyShields(to: session)
        } catch {
            endSession(session.id)
            recoveryMessage = "The session ended because blocking could not be restored. " + error.localizedDescription
        }
    }

    private func applyShields(to session: FocusSession) throws {
        if let selection = session.activitySelection {
            try shields.apply(to: session, selection: selection)
        }
    }

    private func clearShields(for session: FocusSession) {
        if session.activitySelection != nil {
            shields.clear(for: session.id)
        }
    }
}
