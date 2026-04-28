import Foundation
import SwiftUI

public struct DashboardMetric: Identifiable {
    public let id = UUID()
    public let label: String
    public let value: String
    public let sub: String
    public let color: Color
}

public struct UserStat {
    public var tuitionPaid: Int
    public var tuitionReturn: Int
    public var roiPercent: Double
    public var gpax: Double
    public var gpaxTopPercent: Int
    public var creditsEarned: Int
    public var creditsTotal: Int
    public var activityRings: [Double]
    public var trendVsAvg: Double
    public var studyHoursWeek: Double
    public var studyStreakDays: Int
    public var studyTodayIndex: Int
    public var studyDays: [Double]
    public var skillsEarned: Int
    public var skillsTotal: Int
    public var campusAccessData: [Int]
    
    // Dynamic metrics based on faculty
    public var metrics: [DashboardMetric]

    public init(tuitionPaid: Int,
                tuitionReturn: Int,
                roiPercent: Double,
                gpax: Double,
                gpaxTopPercent: Int,
                creditsEarned: Int,
                creditsTotal: Int,
                activityRings: [Double],
                trendVsAvg: Double,
                studyHoursWeek: Double,
                studyStreakDays: Int,
                studyTodayIndex: Int,
                studyDays: [Double],
                skillsEarned: Int,
                skillsTotal: Int,
                campusAccessData: [Int],
                metrics: [DashboardMetric]) {
        self.tuitionPaid = tuitionPaid
        self.tuitionReturn = tuitionReturn
        self.roiPercent = roiPercent
        self.gpax = gpax
        self.gpaxTopPercent = gpaxTopPercent
        self.creditsEarned = creditsEarned
        self.creditsTotal = creditsTotal
        self.activityRings = activityRings
        self.trendVsAvg = trendVsAvg
        self.studyHoursWeek = studyHoursWeek
        self.studyStreakDays = studyStreakDays
        self.studyTodayIndex = studyTodayIndex
        self.studyDays = studyDays
        self.skillsEarned = skillsEarned
        self.skillsTotal = skillsTotal
        self.campusAccessData = campusAccessData
        self.metrics = metrics
    }
}
