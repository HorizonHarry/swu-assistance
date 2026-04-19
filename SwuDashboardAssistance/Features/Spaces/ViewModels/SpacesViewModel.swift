import SwiftUI
import Combine

public class SpacesViewModel: ObservableObject {
    private let dataService: SWUDataServiceProtocol
    
    @Published public var facilities: [Facility] = []
    @Published public var isLoading: Bool = false
    
    public init(dataService: SWUDataServiceProtocol = MockDataStore()) {
        self.dataService = dataService
    }
    
    public func fetchFacilities() {
        self.isLoading = true
        // Mock a network request delay for realism
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            self.facilities = self.dataService.fetchFacilities()
            withAnimation {
                self.isLoading = false
            }
        }
    }
}
