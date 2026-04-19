import SwiftUI

public struct DashboardView: View {
    @StateObject private var viewModel = DashboardViewModel()
    
    public init() {}
    
    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Good Morning,")
                            .font(.subheadline)
                            .foregroundColor(SWUTheme.Colors.mutedForeground)
                        if let name = viewModel.studentProfile?.name {
                            Text(name)
                                .font(.title2.bold())
                                .foregroundColor(SWUTheme.Colors.foreground)
                        } else {
                            Text("Loading...")
                                .font(.title2.bold())
                                .foregroundColor(SWUTheme.Colors.foreground)
                                .redacted(reason: .placeholder)
                        }
                    }
                    Spacer()
                    Image(systemName: "person.crop.circle.fill")
                        .resizable()
                        .frame(width: 45, height: 45)
                        .foregroundColor(SWUTheme.Colors.primary)
                }
                .padding(.top, 10)
                
                // Content
                if viewModel.isLoading || viewModel.userStat == nil {
                    ProgressView()
                        .frame(maxWidth: .infinity, minHeight: 200)
                } else if let stat = viewModel.userStat {
                    // ROI Highlight
                    TuitionROICard(savedAmount: Double(stat.totalMoneySaved))
                    
                    // Activity Hours
                    ActivityRingsView(mandatory: Double(stat.mandatoryHours), elective: Double(stat.electiveHours))
                    
                    // Quick Stats
                    HStack(spacing: 16) {
                        QuickStatCard(title: "Hours Saved", value: "\(Int(stat.totalHoursSaved))h", icon: "clock.fill", color: .blue)
                        QuickStatCard(title: "Public Service", value: "\(Int(stat.publicServiceHours))h", icon: "heart.text.square.fill", color: .pink)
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
            viewModel.fetchData()
        }
    }
}

// Sub-component for Quick Stats
struct QuickStatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title2.bold())
                .foregroundColor(SWUTheme.Colors.foreground)
            
            Text(title)
                .font(.caption)
                .foregroundColor(SWUTheme.Colors.mutedForeground)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }
}

#Preview {
    DashboardView()
}
