import SwiftUI

public struct OpportunitiesView: View {
    @StateObject private var viewModel = OpportunitiesViewModel()
    @State private var showFilter = false

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    searchBar
                    filterChips

                    if viewModel.isLoading && viewModel.allOpportunities.isEmpty {
                        loadingSkeleton
                    } else if let error = viewModel.errorMessage, viewModel.allOpportunities.isEmpty {
                        ErrorStateView(error: error) {
                            Task { await viewModel.fetchOpportunities() }
                        }
                    } else if viewModel.opportunities.isEmpty {
                        emptyResults
                    } else {
                        LazyVStack(spacing: 16) {
                            ForEach(viewModel.opportunities, id: \.id) { op in
                                NavigationLink(value: op) {
                                    OpportunityCard(
                                        opportunity: op,
                                        isFavorite: viewModel.isFavorite(op),
                                        hasApplied: viewModel.hasApplied(op),
                                        onToggleFavorite: { Task { await viewModel.toggleFavorite(op) } }
                                    )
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
                await viewModel.fetchOpportunities()
            }
            .task {
                if viewModel.allOpportunities.isEmpty {
                    await viewModel.fetchOpportunities()
                }
            }
            .navigationDestination(for: Opportunity.self) { op in
                OpportunityDetailView(opportunity: op, viewModel: viewModel)
            }
            .sheet(isPresented: $showFilter) {
                OpportunitiesFilterSheet(viewModel: viewModel)
            }
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Opportunities")
                    .font(.largeTitle.bold())
                    .foregroundColor(SWUTheme.Colors.foreground)
                Text("ทุน, แลกเปลี่ยน และกิจกรรมที่เหมาะกับคุณ")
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
            TextField("ค้นหาชื่อโครงการ, tag", text: $viewModel.searchText)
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
        if viewModel.selectedType != nil || viewModel.showOnlyFavorites {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    if let type = viewModel.selectedType {
                        activeChip(label: type) { viewModel.selectedType = nil }
                    }
                    if viewModel.showOnlyFavorites {
                        activeChip(label: "Favorites") { viewModel.showOnlyFavorites = false }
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
            Text("ไม่พบโอกาสที่ค้นหา")
                .font(.headline)
                .foregroundColor(SWUTheme.Colors.foreground)
            Text("ลองเปลี่ยนคำค้นหรือล้างตัวกรอง")
                .font(.subheadline)
                .foregroundColor(SWUTheme.Colors.mutedForeground)
            Button("ล้างตัวกรอง") { viewModel.resetFilters() }
                .font(.subheadline.weight(.semibold))
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, minHeight: 200)
    }
}

extension Opportunity: Hashable {
    public func hash(into hasher: inout Hasher) { hasher.combine(id) }
    public static func == (lhs: Opportunity, rhs: Opportunity) -> Bool { lhs.id == rhs.id }
}

#Preview {
    OpportunitiesView()
}
