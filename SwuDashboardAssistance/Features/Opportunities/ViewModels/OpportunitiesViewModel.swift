import SwiftUI
import Combine

public class OpportunitiesViewModel: ObservableObject {
    private let dataService: SWUDataServiceProtocol
    
    @Published public var opportunities: [Opportunity] = []
    @Published public var isLoading: Bool = false
    
    public init(dataService: SWUDataServiceProtocol = MockDataStore()) {
        self.dataService = dataService
    }
    
    public func fetchOpportunities() {
        self.isLoading = true
        // Mock a network request delay for realism
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            self.opportunities = self.dataService.fetchOpportunities()
            withAnimation {
                self.isLoading = false
            }
        }
    }
}
