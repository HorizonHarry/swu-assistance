import SwiftUI
import Combine

public class DashboardViewModel: ObservableObject {
    private let dataService: SWUDataServiceProtocol
    
    @Published public var userStat: UserStat?
    @Published public var studentProfile: StudentProfile?
    @Published public var isLoading: Bool = false
    
    public init(dataService: SWUDataServiceProtocol = MockDataStore()) {
        self.dataService = dataService
    }
    
    public func fetchData() {
        self.isLoading = true
        // Mock a network request delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            self.userStat = self.dataService.fetchUserStat()
            self.studentProfile = self.dataService.fetchStudentProfile()
            withAnimation {
                self.isLoading = false
            }
        }
    }
}
