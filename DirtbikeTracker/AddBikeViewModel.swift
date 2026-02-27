import Foundation
import SwiftUI
import PhotosUI
import SwiftData
import Combine

@MainActor
final class AddBikeViewModel: ObservableObject {
    @Published var name: String = ""
    @Published var hoursText: String = ""
    @Published var selectedPhoto: PhotosPickerItem? = nil
    @Published var imageData: Data? = nil
    @Published var template: Template = .twoStrokeMX

    enum Template: String, CaseIterable, Identifiable {
        case twoStrokeMX = "2-Stroke MX"
        case fourStrokeMX = "4-Stroke MX"
        case enduroTrail = "Enduro/Trail"
        var id: String { rawValue }
    }

    var isValid: Bool {
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return false }
        guard Double(hoursText) != nil else { return false }
        return true
    }

    func loadSelectedPhoto() async {
        guard let item = selectedPhoto else { return }
        do {
            if let data = try await item.loadTransferable(type: Data.self) {
                await MainActor.run { self.imageData = data }
            }
        } catch {
            print("Failed to load photo data: \(error)")
        }
    }

    func save(in context: ModelContext) throws {
        let hours = Double(hoursText) ?? 0
        let bike = Bike(name: name.trimmingCharacters(in: .whitespacesAndNewlines), hours: hours, photoData: imageData)
        context.insert(bike)
        // Apply template tasks
        let tasks = tasksForTemplate(template, bike: bike)
        for t in tasks { context.insert(t) }
        try context.save()
    }

    private func tasksForTemplate(_ template: Template, bike: Bike) -> [MaintenanceTask] {
        switch template {
        case .twoStrokeMX:
            return [
                MaintenanceTask(title: "Air Filter", intervalHours: 5, lastServiceAtHours: bike.hours, bike: bike),
                MaintenanceTask(title: "Chain Lube", intervalHours: 3, lastServiceAtHours: bike.hours, bike: bike),
                MaintenanceTask(title: "Top End", intervalHours: 25, lastServiceAtHours: bike.hours, bike: bike)
            ]
        case .fourStrokeMX:
            return [
                MaintenanceTask(title: "Air Filter", intervalHours: 5, lastServiceAtHours: bike.hours, bike: bike),
                MaintenanceTask(title: "Chain Lube", intervalHours: 3, lastServiceAtHours: bike.hours, bike: bike),
                MaintenanceTask(title: "Oil & Filter", intervalHours: 10, lastServiceAtHours: bike.hours, bike: bike)
            ]
        case .enduroTrail:
            return [
                MaintenanceTask(title: "Air Filter", intervalHours: 10, lastServiceAtHours: bike.hours, bike: bike),
                MaintenanceTask(title: "Chain Lube", intervalHours: 5, lastServiceAtHours: bike.hours, bike: bike),
                MaintenanceTask(title: "Tire Check", intervalHours: 8, lastServiceAtHours: bike.hours, bike: bike)
            ]
        }
    }
}

