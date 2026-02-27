import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        GarageView()
    }
}

#Preview {
    GarageView()
        .modelContainer(DataContainer.shared)
}
