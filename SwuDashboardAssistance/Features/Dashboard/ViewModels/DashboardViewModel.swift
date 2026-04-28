import SwiftUI
import Combine

@MainActor
public class DashboardViewModel: ObservableObject {
    private let dataService: SWUDataServiceProtocol

    @Published public var userStat: UserStat?
    @Published public var studentProfile: StudentProfile?
    @Published public var isLoading: Bool = false
    @Published public var errorMessage: String? = nil
    @Published public var schedule: [DailyScheduleItem] = []
    @Published public var carousel: [DashboardOpportunityCarouselItem] = []
    @Published public var announcements: [Announcement] = []

    public init(dataService: SWUDataServiceProtocol = MockDataStore()) {
        self.dataService = dataService
    }

    public func fetchData(profile: StudentProfile?) async {
        guard let profile = profile else { return }
        self.studentProfile = profile
        
        // Don't show loading indicator if we already have data (for silent refreshes)
        if self.userStat == nil {
            self.isLoading = true
        }
        self.errorMessage = nil
        
        do {
            // Fetch everything concurrently
            async let statTask = dataService.fetchUserStat(faculty: profile.faculty)
            async let scheduleTask = dataService.fetchDailySchedule(faculty: profile.faculty)
            async let annTask = dataService.fetchAnnouncements()
            
            let (stat, sched, ann) = try await (statTask, scheduleTask, annTask)
            
            self.userStat = stat
            self.schedule = sched
            self.announcements = ann
            
            // Mock carousel data for now, ideally this would come from the service too
            self.carousel = [
                DashboardOpportunityCarouselItem(
                    tag: "EXCHANGE",
                    title: "Japan Exchange",
                    subtitle: "Waseda Univ. · 2026",
                    daysLeft: 25,
                    gradient: [SWUTheme.Colors.indigoLight, SWUTheme.Colors.indigo]
                ),
                DashboardOpportunityCarouselItem(
                    tag: "SCHOLARSHIP",
                    title: "ทุนเรียนดี",
                    subtitle: "SWU COSCI · ฿50K",
                    daysLeft: 12,
                    gradient: [SWUTheme.Colors.primaryLight, SWUTheme.Colors.primary]
                ),
                DashboardOpportunityCarouselItem(
                    tag: "INTERN",
                    title: "Summer Intern",
                    subtitle: "LINE Thailand",
                    daysLeft: 40,
                    gradient: [SWUTheme.Colors.amberLight, SWUTheme.Colors.amber]
                )
            ]
        } catch let error as SWUAPIError {
            self.errorMessage = error.errorDescription
        } catch {
            self.errorMessage = error.localizedDescription
        }
        
        self.isLoading = false
    }
    
    public func refresh() async {
        await fetchData(profile: studentProfile)
    }
}
