import SwiftUI
import SwiftData

@main
struct HourWrenchApp: App {
    var body: some Scene {
        WindowGroup {
            GarageView()
        }
        .modelContainer(DataContainer.shared)
    }
}
