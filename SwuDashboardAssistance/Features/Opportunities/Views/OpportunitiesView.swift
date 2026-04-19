import SwiftUI

public struct OpportunitiesView: View {
    @StateObject private var viewModel = OpportunitiesViewModel()
    
    public init() {}
    
    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                HStack {
                    Text("Opportunities")
                        .font(.largeTitle.bold())
                        .foregroundColor(SWUTheme.Colors.foreground)
                    Spacer()
                    Button(action: {
                        viewModel.fetchOpportunities()
                    }) {
                        Image(systemName: "slider.horizontal.3")
                            .foregroundColor(SWUTheme.Colors.primary)
                    }
                }
                .padding(.top, 10)
                
                Text("Exclusive scholarships, exchange programs, and activities crafted for you.")
                    .font(.subheadline)
                    .foregroundColor(SWUTheme.Colors.mutedForeground)
                
                // List of Opportunities
                if viewModel.isLoading && viewModel.opportunities.isEmpty {
                    ProgressView()
                        .frame(maxWidth: .infinity, minHeight: 200)
                } else {
                    LazyVStack(spacing: 16) {
                        ForEach(viewModel.opportunities, id: \.id) { op in
                            OpportunityCard(opportunity: op)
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
            if viewModel.opportunities.isEmpty {
                viewModel.fetchOpportunities()
            }
        }
    }
}

#Preview {
    OpportunitiesView()
}
