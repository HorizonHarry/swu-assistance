import SwiftUI

public struct SpacesView: View {
    @StateObject private var viewModel = SpacesViewModel()
    
    public init() {}
    
    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                HStack {
                    Text("Campus Spaces")
                        .font(.largeTitle.bold())
                        .foregroundColor(SWUTheme.Colors.foreground)
                    Spacer()
                    Button(action: {
                        viewModel.fetchFacilities()
                    }) {
                        Image(systemName: "arrow.clockwise")
                            .foregroundColor(SWUTheme.Colors.primary)
                    }
                }
                .padding(.top, 10)
                
                Text("Find vacant co-working spaces and libraries across campuses in real-time.")
                    .font(.subheadline)
                    .foregroundColor(SWUTheme.Colors.mutedForeground)
                
                // List of Facilities
                if viewModel.isLoading && viewModel.facilities.isEmpty {
                    ProgressView()
                        .frame(maxWidth: .infinity, minHeight: 200)
                } else {
                    LazyVStack(spacing: 16) {
                        ForEach(viewModel.facilities, id: \.id) { facility in
                            FacilityCard(facility: facility)
                        }
                    }
                }
            }
            .padding(.horizontal)
            // Extra padding to avoid content hiding behind Island Navigation
            .padding(.bottom, 100)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .withAmbientBackground()
        .onAppear {
            if viewModel.facilities.isEmpty {
                viewModel.fetchFacilities()
            }
        }
    }
}

#Preview {
    SpacesView()
}
