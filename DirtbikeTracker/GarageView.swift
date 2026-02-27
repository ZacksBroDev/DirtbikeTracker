import SwiftUI
import SwiftData

struct GarageView: View {
    init() {}

    @Environment(\.modelContext) private var context
    @Query(sort: [SortDescriptor(\Bike.createdAt, order: .reverse)]) private var bikes: [Bike]
    @Query(sort: [SortDescriptor(\MaintenanceTask.intervalHours)]) private var allTasks: [MaintenanceTask]

    @State private var showingAdd = false

    var body: some View {
        NavigationStack {
            Group {
                if bikes.isEmpty {
                    ContentUnavailableView("No Bikes", systemImage: "motorcycle", description: Text("Add your first bike to get started."))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(bikes) { bike in
                                let tasksForBike = allTasks.filter { $0.bike == bike }
                                NavigationLink {
                                    BikeDetailView(bike: bike)
                                } label: {
                                    BikeCardView(bike: bike, tasks: tasksForBike)
                                }
                            }
                            .padding(.horizontal)
                        }
                        .padding(.vertical)
                    }
                }
            }
            .navigationTitle("Garage")
            .toolbar {
#if os(macOS)
                ToolbarItem(placement: .automatic) {
                    Button(action: { showingAdd = true }) {
                        Label("Add Bike", systemImage: "plus")
                    }
                }
#else
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { showingAdd = true }) {
                        Label("Add Bike", systemImage: "plus")
                    }
                }
#endif
            }
            .sheet(isPresented: $showingAdd) {
                NavigationStack { AddBikeView() }
                    .presentationDetents([.medium, .large])
            }
        }
    }
}

#Preview {
    GarageView()
        .modelContainer(DataContainer.shared)
}
