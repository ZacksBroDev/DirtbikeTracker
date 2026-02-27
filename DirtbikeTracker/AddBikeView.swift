import SwiftUI
import PhotosUI
import SwiftData
import Observation

#if os(iOS) || os(tvOS) || os(visionOS)
import UIKit
#elseif os(macOS)
import AppKit
#endif

@MainActor
struct AddBikeView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @StateObject private var viewModel = AddBikeViewModel()

    var body: some View {
        Form {
            Section("Details") {
                TextField("Name", text: $viewModel.name)
                TextField("Current Hours", text: $viewModel.hoursText)
                #if os(iOS)
                    .keyboardType(.decimalPad)
                #endif
            }

            Section("Photo") {
                let imageData = viewModel.imageData
                PhotosPicker(selection: $viewModel.selectedPhoto, matching: .images) {
                    HStack {
                        if let data = imageData {
                            #if os(iOS) || os(tvOS) || os(visionOS)
                            if let uiImage = UIImage(data: data) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 60, height: 60)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            } else {
                                Image(systemName: "motorcycle")
                                    .font(.title2)
                                    .foregroundStyle(.secondary)
                                    .frame(width: 60, height: 60)
                                    .background(Color.gray.opacity(0.1))
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            #elseif os(macOS)
                            if let nsImage = NSImage(data: data) {
                                Image(nsImage: nsImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 60, height: 60)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            } else {
                                Image(systemName: "motorcycle")
                                    .font(.title2)
                                    .foregroundStyle(.secondary)
                                    .frame(width: 60, height: 60)
                                    .background(Color.gray.opacity(0.1))
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            #endif
                        } else {
                            Image(systemName: "motorcycle")
                                .font(.title2)
                                .foregroundStyle(.secondary)
                                .frame(width: 60, height: 60)
                                .background(Color.gray.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        Text("Choose Photo")
                        Spacer()
                    }
                }
            }

            Section("Template") {
                Picker("Template", selection: $viewModel.template) {
                    ForEach(AddBikeViewModel.Template.allCases) { template in
                        Text(template.rawValue).tag(template)
                    }
                }
                .pickerStyle(.menu)
            }
        }
        .navigationTitle("New Bike")
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Add") {
                    do {
                        try viewModel.save(in: context)
                        dismiss()
                    } catch {
                        // Handle error if needed
                    }
                }
                .disabled(!viewModel.isValid)
            }
        }
        .task(id: viewModel.selectedPhoto) {
            await viewModel.loadSelectedPhoto()
        }
    }
}

#Preview {
    NavigationStack { AddBikeView() }
        .modelContainer(DataContainer.shared)
}
