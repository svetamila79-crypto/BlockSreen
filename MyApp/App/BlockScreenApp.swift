import SwiftUI

@main
struct BlockScreenApp: App {
    private let dependencies = createMockDependencies()
    
    var body: some Scene {
        WindowGroup {
            DashboardView(dependencies: dependencies)
        }
    }
}
