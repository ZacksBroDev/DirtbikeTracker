import SwiftData

// A minimal shared ModelContainer so the app compiles. Replace Schema([]) with your @Model types when ready.
enum DataContainer {
    static let shared: ModelContainer = {
        do {
            // Empty schema for now; add your @Model types here, e.g., Schema([Bike.self, Ride.self])
            let schema = Schema([Bike.self, Ride.self, MaintenanceTask.self])
            return try ModelContainer(for: schema)
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }()
}
