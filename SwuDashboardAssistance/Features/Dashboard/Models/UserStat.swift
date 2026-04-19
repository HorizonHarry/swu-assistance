import Foundation

public struct UserStat {
    public var totalHoursSaved: Double
    public var totalMoneySaved: Int // ROI value
    
    public var mandatoryHours: Int
    public var electiveHours: Int
    public var publicServiceHours: Int
    
    public init(totalHoursSaved: Double, totalMoneySaved: Int, mandatoryHours: Int, electiveHours: Int, publicServiceHours: Int) {
        self.totalHoursSaved = totalHoursSaved
        self.totalMoneySaved = totalMoneySaved
        self.mandatoryHours = mandatoryHours
        self.electiveHours = electiveHours
        self.publicServiceHours = publicServiceHours
    }
}
