import SwiftUI

public struct SpacesFilterSheet: View {
    @ObservedObject public var viewModel: SpacesViewModel
    @Environment(\.dismiss) private var dismiss

    public init(viewModel: SpacesViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("วิทยาเขต")) {
                    campusPicker
                }
                Section(header: Text("หมวดหมู่")) {
                    categoryPicker
                }
                Section(header: Text("ตัวเลือกอื่น")) {
                    Toggle("เฉพาะห้องที่จองได้", isOn: $viewModel.showOnlyBookable)
                }
                Section(header: Text("เรียงลำดับ")) {
                    Picker("เรียงตาม", selection: $viewModel.sortOption) {
                        ForEach(SpacesSortOption.allCases) { opt in
                            Text(opt.rawValue).tag(opt)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }

                Section {
                    Button(role: .destructive) {
                        viewModel.resetFilters()
                    } label: {
                        Label("ล้างตัวกรองทั้งหมด", systemImage: "arrow.counterclockwise")
                    }
                }
            }
            .navigationTitle("ตัวกรอง")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("เสร็จสิ้น") { dismiss() }
                        .bold()
                }
            }
        }
    }

    private var campusPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Button(action: { viewModel.selectedCampus = nil }) {
                    chip(label: "ทั้งหมด", selected: viewModel.selectedCampus == nil)
                }
                .buttonStyle(.plain)
                ForEach(viewModel.availableCampuses, id: \.self) { campus in
                    Button(action: { viewModel.selectedCampus = campus }) {
                        chip(label: campus, selected: viewModel.selectedCampus == campus)
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
            }
        }
    }

    private var categoryPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            let cols = [GridItem(.adaptive(minimum: 100), spacing: 8)]
            LazyVGrid(columns: cols, spacing: 8) {
                Button(action: { viewModel.selectedCategory = nil }) {
                    chip(label: "ทั้งหมด", selected: viewModel.selectedCategory == nil)
                }
                .buttonStyle(.plain)
                ForEach(viewModel.availableCategories, id: \.self) { cat in
                    Button(action: { viewModel.selectedCategory = cat }) {
                        chip(label: cat, selected: viewModel.selectedCategory == cat)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func chip(label: String, selected: Bool) -> some View {
        Text(label)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(selected ? SWUTheme.Colors.primary : SWUTheme.Colors.muted)
            .foregroundColor(selected ? SWUTheme.Colors.primaryForeground : SWUTheme.Colors.foreground)
            .cornerRadius(20)
    }
}
