import SwiftUI

public struct DashboardOpportunityCarouselItem: Identifiable {
    public let id = UUID()
    public let tag: String
    public let title: String
    public let subtitle: String
    public let daysLeft: Int
    public let gradient: [Color]

    public init(tag: String, title: String, subtitle: String, daysLeft: Int, gradient: [Color]) {
        self.tag = tag
        self.title = title
        self.subtitle = subtitle
        self.daysLeft = daysLeft
        self.gradient = gradient
    }
}
