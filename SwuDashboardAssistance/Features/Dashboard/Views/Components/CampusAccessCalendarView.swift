import SwiftUI

struct CampusAccessCalendarView: View {
    let accessData: [Int] // Kept for compatibility with DashboardView
    
    @State private var weekDates: [Date] = []
    @State private var selectedDate: Date = Date()
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Class Schedule")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(SWUTheme.Colors.foreground)
                    Text("ตารางเรียนสัปดาห์นี้")
                        .font(.system(size: 11))
                        .foregroundColor(SWUTheme.Colors.mutedForeground)
                }
                Spacer()
                
                Button(action: { 
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedDate = Date()
                    }
                }) {
                    Text("วันนี้")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(SWUTheme.Colors.primary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(SWUTheme.Colors.primary.opacity(0.1))
                        .cornerRadius(12)
                }
            }
            
            // Single Row Calendar (Apple Calendar Style)
            HStack(spacing: 0) {
                ForEach(0..<7, id: \.self) { index in
                    let date = weekDates.indices.contains(index) ? weekDates[index] : Date()
                    let isSelected = Calendar.current.isDate(date, inSameDayAs: selectedDate)
                    let isToday = Calendar.current.isDateInToday(date)
                    let hasClasses = !mockSchedule(for: date).isEmpty
                    
                    VStack(spacing: 8) {
                        Text(dayAbbreviation(for: date))
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(isSelected ? SWUTheme.Colors.primary : SWUTheme.Colors.mutedForeground)
                        
                        ZStack {
                            if isSelected {
                                Circle()
                                    .fill(SWUTheme.Colors.primary)
                                    .frame(width: 32, height: 32)
                            } else if isToday {
                                Circle()
                                    .fill(SWUTheme.Colors.primary.opacity(0.2))
                                    .frame(width: 32, height: 32)
                            }
                            
                            Text(dateNumber(for: date))
                                .font(.system(size: 16, weight: isSelected || isToday ? .bold : .regular))
                                .foregroundColor(isSelected ? .white : (isToday ? SWUTheme.Colors.primary : SWUTheme.Colors.foreground))
                        }
                        
                        Circle()
                            .fill(hasClasses ? SWUTheme.Colors.mutedForeground : Color.clear)
                            .frame(width: 4, height: 4)
                    }
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedDate = date
                        }
                        let generator = UISelectionFeedbackGenerator()
                        generator.selectionChanged()
                    }
                }
            }
            
            Divider().background(SWUTheme.Colors.border)
            
            // Schedule List
            let dailyItems = mockSchedule(for: selectedDate)
            if dailyItems.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "calendar.badge.minus")
                        .font(.system(size: 24))
                        .foregroundColor(SWUTheme.Colors.mutedForeground.opacity(0.5))
                    Text("ไม่มีคลาสเรียนในวันนี้")
                        .font(.system(size: 13))
                        .foregroundColor(SWUTheme.Colors.mutedForeground)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
            } else {
                VStack(spacing: 12) {
                    ForEach(dailyItems) { item in
                        scheduleRow(item)
                    }
                }
            }
        }
        .padding(16)
        .background(SWUTheme.Colors.card)
        .cornerRadius(18)
        .softShadow()
        .onAppear {
            generateWeekDates()
        }
    }
    
    private func scheduleRow(_ item: DailyScheduleItem) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(item.accent.color.opacity(0.1))
                    .frame(width: 36, height: 36)
                Image(systemName: "book.closed.fill")
                    .font(.system(size: 14))
                    .foregroundColor(item.accent.color)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(SWUTheme.Colors.foreground)
                Text(item.subtitle)
                    .font(.system(size: 12))
                    .foregroundColor(SWUTheme.Colors.mutedForeground)
            }
            Spacer()
        }
        .padding(12)
        .background(SWUTheme.Colors.muted.opacity(0.5))
        .cornerRadius(12)
    }
    
    private func mockSchedule(for date: Date) -> [DailyScheduleItem] {
        let weekday = Calendar.current.component(.weekday, from: date)
        // 1 = Sun, 2 = Mon, 3 = Tue, 4 = Wed, 5 = Thu, 6 = Fri, 7 = Sat
        switch weekday {
        case 2: // Monday
            return [
                DailyScheduleItem(title: "Interaction Design", subtitle: "13:30 – 16:30 | อ.ดร. วรัญญา", tag: "LIVE", accent: .indigo)
            ]
        case 3: // Tuesday
            return [
                DailyScheduleItem(title: "Mobile App Dev", subtitle: "09:30 – 12:00 | อาคาร 14", tag: "NEXT", accent: .amber)
            ]
        case 4: // Wednesday
            return [
                DailyScheduleItem(title: "User Experience Research", subtitle: "09:30 – 12:00 | Lab 2", tag: "DONE", accent: .emerald),
                DailyScheduleItem(title: "Software Engineering", subtitle: "13:30 – 17:00 | อาคาร 14", tag: "NEXT", accent: .red)
            ]
        default:
            return []
        }
    }
    
    private func generateWeekDates() {
        let calendar = Calendar.current
        let today = Date()
        
        // Find Monday of the current week (Assuming week starts on Monday for Thailand)
        var components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: today)
        components.weekday = 2 // Monday
        guard let startOfWeek = calendar.date(from: components) else {
            return
        }
        
        var dates: [Date] = []
        for i in 0..<7 {
            if let date = calendar.date(byAdding: .day, value: i, to: startOfWeek) {
                dates.append(date)
            }
        }
        weekDates = dates
    }
    
    private func dayAbbreviation(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "th_TH")
        formatter.dateFormat = "E"
        return formatter.string(from: date).prefix(1).uppercased()
    }
    
    private func dateNumber(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }
}

#Preview {
    CampusAccessCalendarView(accessData: [])
        .padding()
        .background(Color.gray.opacity(0.1))
}