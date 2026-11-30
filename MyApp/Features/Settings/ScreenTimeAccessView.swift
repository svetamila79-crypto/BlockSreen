import FamilyControls
import SwiftUI

struct ScreenTimeAccessView<AuthorizedContent: View>: View {
    #if !targetEnvironment(simulator)
    @ObservedObject private var authorization = AuthorizationCenter.shared
    #endif
    @State private var requesting = false
    @State private var errorMessage: String?
    @ViewBuilder var authorizedContent: () -> AuthorizedContent

    var body: some View {
        #if targetEnvironment(simulator)
        Text("App blocking is available on a physical iPhone or iPad.")
            .foregroundStyle(.secondary)
        #else
        if authorization.authorizationStatus.grantsBlocking {
            Label("Screen Time access allowed", systemImage: "checkmark.circle")
            authorizedContent()
        } else {
            Button("Allow Screen Time access") {
                requesting = true
                Task {
                    defer { requesting = false }
                    do {
                        try await authorization.requestAuthorization(for: .individual)
                    } catch {
                        errorMessage = error.localizedDescription
                    }
                }
            }
            .disabled(requesting)
            if authorization.authorizationStatus == .denied {
                Text("You can review Screen Time access in Settings.").foregroundStyle(.secondary)
            }
            if let errorMessage { Text(errorMessage).foregroundStyle(.secondary) }
        }
        #endif
    }
}
