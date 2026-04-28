import SwiftUI

// Deprecated in favor of HeroNowCard in V1
public struct HeroROICard: View {
    public let stat: UserStat
    public init(stat: UserStat) { self.stat = stat }
    public var body: some View { EmptyView() }
}
