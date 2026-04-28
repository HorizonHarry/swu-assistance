import SwiftUI

// Deprecated in favor of V1 layouts
public struct WeekBarsCard: View {
    public let stat: UserStat
    public init(stat: UserStat) { self.stat = stat }
    public var body: some View { EmptyView() }
}
