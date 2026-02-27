import SwiftUI

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

struct BikeCardView: View {
    let bike: Bike
    let tasks: [MaintenanceTask]

    private var status: (text: String, color: Color) {
        // Determine status based on task due relative to current bike hours
        let current = bike.hours
        let overdue = tasks.contains { current >= $0.nextDueHours }
        if overdue {
            return ("Overdue", .red)
        }
        let dueSoon = tasks.contains { ($0.nextDueHours - current) <= 2.0 }
        if dueSoon {
            return ("Due Soon", .orange)
        }
        return ("Ready", .green)
    }

    var body: some View {
        HStack(spacing: 12) {
            bikeImage
                .scaledToFill()
                .frame(width: 56, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(bike.name)
                    .font(.headline)
                    .foregroundStyle(.primary)
                Text("Hours: \(bike.hours, specifier: "%.1f")")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text(status.text)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(
                    Capsule().fill(status.color.gradient)
                )
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.background)
                .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 4)
        )
    }

    @ViewBuilder
    private var bikeImage: some View {
        if let data = bike.photoData {
#if canImport(UIKit)
            if let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .renderingMode(.original)
                    .resizable()
            } else {
                placeholderImage
            }
#elseif canImport(AppKit)
            if let nsImage = NSImage(data: data) {
                Image(nsImage: nsImage)
                    .renderingMode(.original)
                    .resizable()
            } else {
                placeholderImage
            }
#else
            placeholderImage
#endif
        } else {
            placeholderImage
        }
    }

    private var placeholderImage: some View {
        Image(systemName: "motorcycle")
            .resizable()
            .symbolRenderingMode(.hierarchical)
            .foregroundStyle(.secondary)
            .background(Color.gray.opacity(0.1))
    }
}

#Preview {
    let bike = Bike(name: "YZ250", hours: 12.3)
    let tasks: [MaintenanceTask] = [
        MaintenanceTask(title: "Air Filter", intervalHours: 5, lastServiceAtHours: 10, bike: bike),
        MaintenanceTask(title: "Oil Change", intervalHours: 10, lastServiceAtHours: 5, bike: bike)
    ]
    BikeCardView(bike: bike, tasks: tasks)
        .padding()
        .background(.background)
}
