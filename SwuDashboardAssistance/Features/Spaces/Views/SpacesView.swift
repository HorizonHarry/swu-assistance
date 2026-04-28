import SwiftUI

public struct SpacesView: View {
    @StateObject private var viewModel = SpacesViewModel()
    @State private var showFilter = false

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    searchBar
                    filterChips

                    if viewModel.isLoading && viewModel.allFacilities.isEmpty {
                        loadingSkeleton
                    } else if let error = viewModel.errorMessage, viewModel.allFacilities.isEmpty {
                        ErrorStateView(error: error) {
                            Task { await viewModel.fetchFacilities() }
                        }
                    } else if viewModel.facilities.isEmpty {
                        emptyResults
                    } else {
                        LazyVStack(spacing: 16) {
                            ForEach(viewModel.facilities, id: \.id) { facility in
                                NavigationLink(value: facility) {
                                    FacilityCard(facility: facility)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 110)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .withAmbientBackground()
            .refreshable {
                await viewModel.fetchFacilities()
            }
            .task {
                if viewModel.allFacilities.isEmpty {
                    await viewModel.fetchFacilities()
                }
            }
            .navigationDestination(for: Facility.self) { facility in
                FacilityDetailView(facility: facility, viewModel: viewModel)
            }
            .sheet(isPresented: $showFilter) {
                SpacesFilterSheet(viewModel: viewModel)
            }
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Campus Spaces")
                    .font(.largeTitle.bold())
                    .foregroundColor(SWUTheme.Colors.foreground)
                Text("ค้นหาพื้นที่ว่างข้ามวิทยาเขตแบบเรียลไทม์")
                    .font(.subheadline)
                    .foregroundColor(SWUTheme.Colors.mutedForeground)
            }
            Spacer()
            Button(action: { showFilter = true }) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(SWUTheme.Colors.foreground)
                        .padding(12)
                        .background(SWUTheme.Colors.muted)
                        .clipShape(Circle())
                    if viewModel.activeFilterCount > 0 {
                        Circle()
                            .fill(SWUTheme.Colors.primary)
                            .frame(width: 12, height: 12)
                            .overlay(Text("\(viewModel.activeFilterCount)").font(.system(size: 8, weight: .bold)).foregroundColor(.white))
                            .offset(x: 2, y: -2)
                    }
                }
            }
            .buttonStyle(.plain)
        }
        .padding(.top, 10)
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(SWUTheme.Colors.mutedForeground)
            TextField("ค้นหาชื่อห้อง, สถานที่, หมวดหมู่", text: $viewModel.searchText)
                .textFieldStyle(.plain)
                .autocorrectionDisabled()
            if !viewModel.searchText.isEmpty {
                Button(action: { viewModel.searchText = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(SWUTheme.Colors.mutedForeground)
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(SWUTheme.Colors.muted)
        .cornerRadius(SWUTheme.Layout.radius)
    }

    @ViewBuilder
    private var filterChips: some View {
        if viewModel.selectedCampus != nil || viewModel.selectedCategory != nil || viewModel.showOnlyBookable {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    if let campus = viewModel.selectedCampus {
                        activeChip(label: campus) { viewModel.selectedCampus = nil }
                    }
                    if let category = viewModel.selectedCategory {
                        activeChip(label: category) { viewModel.selectedCategory = nil }
                    }
                    if viewModel.showOnlyBookable {
                        activeChip(label: "จองได้") { viewModel.showOnlyBookable = false }
                    }
                }
            }
        }
    }

    private func activeChip(label: String, onRemove: @escaping () -> Void) -> some View {
        HStack(spacing: 6) {
            Text(label).font(.caption.weight(.semibold))
            Button(action: onRemove) {
                Image(systemName: "xmark.circle.fill").font(.caption)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(SWUTheme.Colors.primary.opacity(0.15))
        .foregroundColor(SWUTheme.Colors.primary)
        .cornerRadius(16)
    }

    private var loadingSkeleton: some View {
        VStack(spacing: 16) {
            ForEach(0..<3, id: \.self) { _ in
                RoundedRectangle(cornerRadius: SWUTheme.Layout.radius)
                    .fill(SWUTheme.Colors.muted)
                    .frame(height: 140)
                    .shimmer()
            }
        }
    }

    private var emptyResults: some View {
        VStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 40))
                .foregroundColor(SWUTheme.Colors.mutedForeground)
            Text("ไม่พบพื้นที่ที่ค้นหา")
                .font(.headline)
                .foregroundColor(SWUTheme.Colors.foreground)
            Text("ลองเปลี่ยนคำค้นหรือปรับตัวกรอง")
                .font(.subheadline)
                .foregroundColor(SWUTheme.Colors.mutedForeground)
            Button("ล้างตัวกรอง") { viewModel.resetFilters() }
                .font(.subheadline.weight(.semibold))
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, minHeight: 200)
    }
}

extension Facility: Hashable {
    public func hash(into hasher: inout Hasher) { hasher.combine(id) }
    public static func == (lhs: Facility, rhs: Facility) -> Bool { lhs.id == rhs.id }
}

#Preview {
    SpacesView()
}
