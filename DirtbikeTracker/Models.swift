import Foundation
import SwiftData

@Model
final class Bike {
    var name: String
    var hours: Double
    var createdAt: Date
    var photoData: Data?

    init(name: String, hours: Double = 0, createdAt: Date = .now, photoData: Data? = nil) {
        self.name = name
        self.hours = hours
        self.createdAt = createdAt
        self.photoData = photoData
    }
}

@Model
final class Ride {
    var date: Date
    var durationHours: Double
    var notes: String?
    var bike: Bike?

    init(date: Date = .now, durationHours: Double, notes: String? = nil, bike: Bike? = nil) {
        self.date = date
        self.durationHours = durationHours
        self.notes = notes
        self.bike = bike
    }
}
@Model
final class MaintenanceTask {
    var title: String
    var intervalHours: Double
    var lastServiceAtHours: Double
    var bike: Bike?

    init(title: String, intervalHours: Double, lastServiceAtHours: Double = 0, bike: Bike? = nil) {
        self.title = title
        self.intervalHours = intervalHours
        self.lastServiceAtHours = lastServiceAtHours
        self.bike = bike
    }

    // Computed helpers (not persisted)
    var nextDueHours: Double { lastServiceAtHours + intervalHours }

    func markServiced(at hours: Double) {
        lastServiceAtHours = hours
    }
}

