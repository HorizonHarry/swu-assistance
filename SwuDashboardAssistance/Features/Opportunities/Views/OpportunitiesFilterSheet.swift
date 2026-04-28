import SwiftUI

public struct OpportunitiesFilterSheet: View {
    @ObservedObject public var viewModel: OpportunitiesViewModel
    @Environment(\.dismiss) private var dismiss

    public init(viewModel: OpportunitiesViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("ประเภท")) {
                    typePicker
                }
                Section(header: Text("ตัวเลือก")) {
                    Toggle("เฉพาะที่บันทึกไว้ (Favorites)", isOn: $viewModel.showOnlyFavorites)
                }
                Section(header: Text("เรียงลำดับ")) {
                    Picker("เรียงตาม", selection: $viewModel.sortOption) {
                        ForEach(OpportunitiesSortOption.allCases) { opt in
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

    private var typePicker: some View {
        let cols = [GridItem(.adaptive(minimum: 100), spacing: 8)]
        return LazyVGrid(columns: cols, spacing: 8) {
            Button(action: { viewModel.selectedType = nil }) {
                chip(label: "ทั้งหมด", selected: viewModel.selectedType == nil)
            }
            .buttonStyle(.plain)
            ForEach(viewModel.availableTypes, id: \.self) { type in
                Button(action: { viewModel.selectedType = type }) {
                    chip(label: type, selected: viewModel.selectedType == type)
                }
                .buttonStyle(.plain)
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
