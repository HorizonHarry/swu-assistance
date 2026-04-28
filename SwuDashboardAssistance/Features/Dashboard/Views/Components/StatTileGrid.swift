import SwiftUI

// Deprecated in favor of AcademicMetricsView in V1
public struct StatTileGrid: View {
    public let stat: UserStat
    public init(stat: UserStat) { self.stat = stat }
    public var body: some View { EmptyView() }
}
