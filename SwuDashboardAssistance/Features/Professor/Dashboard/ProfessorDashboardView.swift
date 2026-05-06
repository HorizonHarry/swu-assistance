import SwiftUI

public struct ProfessorDashboardView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var dashboardViewModel = ProfessorDashboardViewModel()
    
    public init() {}
    
    public var body: some View {
        ScrollView {
            VStack(spacing: SWUTheme.Spacing.lg) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("สวัสดี,")
                            .font(SWUTheme.Typography.subheadline)
                            .foregroundColor(SWUTheme.Colors.Professor.textSecondary)
                        
                        Text(authViewModel.currentProfessor?.name ?? "อาจารย์")
                            .font(SWUTheme.Typography.title)
                            .foregroundColor(SWUTheme.Colors.Professor.textPrimary)
                    }
                    Spacer()
                    
                    Image(systemName: "person.crop.circle.fill")
                        .resizable()
                        .frame(width: 44, height: 44)
                        .foregroundColor(SWUTheme.Colors.Professor.primaryBlue)
                }
                .padding(.horizontal, SWUTheme.Spacing.md)
                .padding(.top, SWUTheme.Spacing.xl)
                
                // Quick Actions Bento Box
                HStack(spacing: SWUTheme.Spacing.md) {
                    QuickActionWidget(title: "สร้างคลาสใหม่", icon: "plus.circle.fill", color: SWUTheme.Colors.Professor.primaryBlue)
                    QuickActionWidget(title: "จัดการเอกสาร", icon: "folder.fill", color: SWUTheme.Colors.Professor.secondarySubject)
                }
                .padding(.horizontal, SWUTheme.Spacing.md)
                
                // Today's Classes
                VStack(alignment: .leading, spacing: SWUTheme.Spacing.sm) {
                    Text("คลาสเรียนวันนี้")
                        .font(SWUTheme.Typography.headline)
                        .foregroundColor(SWUTheme.Colors.Professor.textPrimary)
                        .padding(.horizontal, SWUTheme.Spacing.md)
                    
                    VStack(spacing: SWUTheme.Spacing.md) {
                        if dashboardViewModel.isLoading {
                            ProgressView()
                                .padding()
                        } else if dashboardViewModel.todayClasses.isEmpty {
                            Text("ไม่มีคลาสเรียนวันนี้")
                                .font(SWUTheme.Typography.caption)
                                .foregroundColor(.secondary)
                                .padding()
                        } else {
                            ForEach(dashboardViewModel.todayClasses) { course in
                                ClassWidget(
                                    courseCode: course.courseCode,
                                    courseName: course.courseName,
                                    time: "09:30 - 12:30", // Placeholder for now
                                    room: course.room,
                                    students: course.enrolledStudents,
                                    attended: course.attendedToday,
                                    isActive: false // Could be calculated based on current time
                                )
                            }
                        }
                    }
                    .padding(.horizontal, SWUTheme.Spacing.md)
                }
                
                // Weekly Schedule & Exam Calendar
                HStack(alignment: .top, spacing: SWUTheme.Spacing.md) {
                    // Weekly Schedule Strip
                    VStack(alignment: .leading) {
                        Text("ตารางสอนรายสัปดาห์")
                            .font(SWUTheme.Typography.subheadline)
                            .foregroundColor(SWUTheme.Colors.Professor.textSecondary)
                        
                        VStack(spacing: 8) {
                            WeeklyBar(day: "จ", value: 0.8, color: SWUTheme.Colors.Professor.primaryBlue)
                            WeeklyBar(day: "อ", value: 0.3, color: SWUTheme.Colors.Professor.secondarySubject)
                            WeeklyBar(day: "พ", value: 0.5, color: SWUTheme.Colors.warning)
                            WeeklyBar(day: "พฤ", value: 0.9, color: SWUTheme.Colors.Professor.primaryBlue)
                            WeeklyBar(day: "ศ", value: 0.1, color: SWUTheme.Colors.Professor.secondarySubject)
                        }
                        .padding()
                        .background(SWUTheme.Colors.Professor.cardBackground)
                        .cornerRadius(SWUTheme.Layout.cardRadius)
                        .overlay(
                            RoundedRectangle(cornerRadius: SWUTheme.Layout.cardRadius)
                                .stroke(SWUTheme.Colors.Professor.cardBorder, lineWidth: 1)
                        )
                    }
                    .frame(maxWidth: .infinity)
                    
                    // Exam Calendar
                    VStack(alignment: .leading) {
                        Text("สอบที่ใกล้จะถึง")
                            .font(SWUTheme.Typography.subheadline)
                            .foregroundColor(SWUTheme.Colors.Professor.textSecondary)
                        
                        VStack(spacing: 12) {
                            HStack {
                                Text("15 พ.ค.")
                                    .font(SWUTheme.Typography.captionBold)
                                    .foregroundColor(SWUTheme.Colors.Professor.primaryBlue)
                                Spacer()
                                Text("SWU101 Midterm")
                                    .font(SWUTheme.Typography.caption)
                                    .foregroundColor(SWUTheme.Colors.Professor.textPrimary)
                            }
                            HStack {
                                Text("20 พ.ค.")
                                    .font(SWUTheme.Typography.captionBold)
                                    .foregroundColor(SWUTheme.Colors.Professor.secondarySubject)
                                Spacer()
                                Text("CS201 Project")
                                    .font(SWUTheme.Typography.caption)
                                    .foregroundColor(SWUTheme.Colors.Professor.textPrimary)
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                        .background(SWUTheme.Colors.Professor.cardBackground)
                        .cornerRadius(SWUTheme.Layout.cardRadius)
                        .overlay(
                            RoundedRectangle(cornerRadius: SWUTheme.Layout.cardRadius)
                                .stroke(SWUTheme.Colors.Professor.cardBorder, lineWidth: 1)
                        )
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding(.horizontal, SWUTheme.Spacing.md)
                
                Spacer(minLength: 120) // For navigation island
            }
        }
        .background(SWUTheme.Colors.Professor.pageBackground.edgesIgnoringSafeArea(.all))
    }
}

struct QuickActionWidget: View {
    let title: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 28))
                .foregroundColor(color)
            Text(title)
                .font(SWUTheme.Typography.subheadline)
                .foregroundColor(SWUTheme.Colors.Professor.textPrimary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(SWUTheme.Colors.Professor.cardBackground)
        .cornerRadius(SWUTheme.Layout.cardRadius)
        .overlay(
            RoundedRectangle(cornerRadius: SWUTheme.Layout.cardRadius)
                .stroke(SWUTheme.Colors.Professor.cardBorder, lineWidth: 1)
        )
    }
}

struct ClassWidget: View {
    let courseCode: String
    let courseName: String
    let time: String
    let room: String
    let students: Int
    let attended: Int?
    let isActive: Bool
    
    var body: some View {
        HStack(spacing: 16) {
            // Status Indicator
            RoundedRectangle(cornerRadius: 4)
                .fill(isActive ? SWUTheme.Colors.Professor.primaryBlue : SWUTheme.Colors.Professor.cardBorder)
                .frame(width: 4)
            
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(courseCode)
                        .font(SWUTheme.Typography.captionBold)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(isActive ? SWUTheme.Colors.Professor.primaryBlue : SWUTheme.Colors.Professor.cardAccent)
                        .foregroundColor(isActive ? SWUTheme.Colors.Professor.textOnBlueLight : SWUTheme.Colors.Professor.primaryBlue)
                        .cornerRadius(20)
                    
                    Spacer()
                    
                    HStack(spacing: 8) {
                        if let attended = attended {
                            HStack(spacing: 4) {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 10))
                                Text("\(attended)")
                                    .font(SWUTheme.Typography.captionBold)
                            }
                            .foregroundColor(SWUTheme.Colors.success)
                        }
                        
                        HStack(spacing: 4) {
                            Image(systemName: "person.2.fill")
                                .font(.system(size: 10))
                            Text("\(students)")
                                .font(SWUTheme.Typography.caption)
                        }
                        .foregroundColor(SWUTheme.Colors.Professor.textSecondary)
                    }
                }
                
                Text(courseName)
                    .font(SWUTheme.Typography.headline)
                    .foregroundColor(SWUTheme.Colors.Professor.textPrimary)
                
                HStack {
                    Label(time, systemImage: "clock")
                    Spacer()
                    Label(room, systemImage: "mappin.and.ellipse")
                }
                .font(SWUTheme.Typography.caption)
                .foregroundColor(SWUTheme.Colors.Professor.textSecondary)
            }
        }
        .padding()
        .background(SWUTheme.Colors.Professor.cardBackground)
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(isActive ? SWUTheme.Colors.Professor.tintedBorder : SWUTheme.Colors.Professor.cardBorder, lineWidth: isActive ? 2 : 1)
        )
        .shadow(color: isActive ? SWUTheme.Colors.Professor.primaryBlue.opacity(0.1) : Color.clear, radius: 8, x: 0, y: 4)
    }
}

struct WeeklyBar: View {
    let day: String
    let value: CGFloat
    let color: Color
    
    var body: some View {
        HStack {
            Text(day)
                .font(SWUTheme.Typography.captionBold)
                .foregroundColor(SWUTheme.Colors.Professor.textSecondary)
                .frame(width: 20, alignment: .leading)
            
            GeometryReader { geo in
                RoundedRectangle(cornerRadius: 4)
                    .fill(color)
                    .frame(width: geo.size.width * value, height: 8)
            }
            .frame(height: 8)
        }
    }
}
