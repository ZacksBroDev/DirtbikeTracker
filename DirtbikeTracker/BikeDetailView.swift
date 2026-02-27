import SwiftUI
import SwiftData

struct BikeDetailView: View {
    let bike: Bike

    @Environment(\.modelContext) private var context
    @Query(sort: [SortDescriptor(\MaintenanceTask.intervalHours)]) private var allTasks: [MaintenanceTask]

    private var tasksForBike: [MaintenanceTask] {
        allTasks.filter { $0.bike == bike }
    }

    var body: some View {
        List {
            sectionHeader

            if tasksForBike.isEmpty {
                Section("Maintenance") {
                    ContentUnavailableView("No Tasks", systemImage: "wrench.and.screwdriver", description: Text("Tasks will be created when you add this bike with a template."))
                }
            } else {
                Section("Maintenance") {
                    ForEach(tasksForBike) { task in
                        taskRow(for: task)
                    }
                }
            }
        }
        .navigationTitle(bike.name)
#if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
#endif
    }

    private var sectionHeader: some View {
        Section {
            HStack(spacing: 16) {
                BikeCardView(bike: bike, tasks: tasksForBike)
            }
        }
    }

    @ViewBuilder
    private func taskRow(for task: MaintenanceTask) -> some View {
        let current = bike.hours
        let remaining = max(task.nextDueHours - current, 0)
        let total = max(task.intervalHours, 0.1)
        let progress = 1 - min(max(remaining / total, 0), 1)

        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(.headline)
                Text("Every \(task.intervalHours, specifier: "%.0f") hours • Last at \(task.lastServiceAtHours, specifier: "%.1f")h")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                ProgressView(value: progress) {
                    Text("\(remaining, specifier: "%.1f")h remaining")
                }
                .tint(progress >= 1 ? .red : (progress > 0.7 ? .orange : .green))
            }

            Spacer()

            Button {
                markServiced(task: task)
            } label: {
                Text("Done")
                    .font(.footnote.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(
                        Capsule().fill(Color.accentColor.opacity(0.15))
                    )
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 4)
    }

    private func markServiced(task: MaintenanceTask) {
        task.markServiced(at: bike.hours)
        do {
            try context.save()
        } catch {
            // In a real app you might surface an alert; for now we silently ignore.
        }
    }
}

#Preview {
    let container = DataContainer.shared
    let context = container.mainContext
    let bike = Bike(name: "Test Bike", hours: 10)
    let task = MaintenanceTask(title: "Oil Change", intervalHours: 10, lastServiceAtHours: 5, bike: bike)
    context.insert(bike)
    context.insert(task)

    return NavigationStack {
        BikeDetailView(bike: bike)
            .modelContainer(container)
    }
}

