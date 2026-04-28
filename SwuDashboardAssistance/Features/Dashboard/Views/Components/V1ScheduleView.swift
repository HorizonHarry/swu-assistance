import SwiftUI

struct V1ScheduleItem: View {
    let color: Color
    let iconName: String
    let title: String
    let time: String
    let tag: String
    let tagColor: Color
    var isDone: Bool = false
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(color.opacity(0.1))
                    .frame(width: 32, height: 32)
                Image(systemName: iconName)
                    .font(.system(size: 14))
                    .foregroundColor(color)
            }
            .padding(.leading, 4)
            
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .tracking(-0.2)
                    .strikethrough(isDone)
                    .foregroundColor(isDone ? SWUTheme.Colors.mutedForeground : SWUTheme.Colors.foreground)
                
                Text(time)
                    .font(.system(size: 11))
                    .foregroundColor(SWUTheme.Colors.mutedForeground)
            }
            
            Spacer()
            
            Text(tag)
                .font(.system(size: 9, weight: .bold))
                .tracking(0.6)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(tagColor.opacity(0.1))
                .foregroundColor(tagColor)
                .cornerRadius(6)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(SWUTheme.Colors.card)
        .cornerRadius(14)
        .softShadow()
        .overlay(
            Rectangle()
                .fill(color)
                .frame(width: 3)
                .padding(.vertical, 0)
            , alignment: .leading
        )
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

struct V1ScheduleView: View {
    let items: [DailyScheduleItem]
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("วันนี้")
                    .font(.system(size: 16, weight: .bold))
                    .tracking(-0.3)
                Spacer()
                HStack(spacing: 3) {
                    Text("ดูทั้งหมด")
                    Image(systemName: "chevron.right")
                        .font(.system(size: 10))
                }
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(SWUTheme.Colors.primary)
            }
            .padding(.horizontal, 4)
            .padding(.bottom, 2)
            
            if items.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "calendar.badge.minus")
                        .font(.system(size: 24))
                        .foregroundColor(SWUTheme.Colors.mutedForeground.opacity(0.5))
                    Text("วันนี้ไม่มีตารางเรียนหรือกิจกรรม")
                        .font(.system(size: 13))
                        .foregroundColor(SWUTheme.Colors.mutedForeground)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 30)
                .background(SWUTheme.Colors.card)
                .cornerRadius(14)
                .softShadow()
            } else {
                VStack(spacing: 8) {
                    ForEach(items) { item in
                        V1ScheduleItem(
                            color: item.accent.color,
                            iconName: icon(for: item.tag),
                            title: item.title,
                            time: item.subtitle,
                            tag: item.tag,
                            tagColor: item.accent.color,
                            isDone: item.tag == "DONE"
                        )
                    }
                }
            }
        }
    }
    
    private func icon(for tag: String) -> String {
        switch tag {
        case "LIVE": return "play.circle.fill"
        case "DUE": return "clock.fill"
        case "DONE": return "checkmark.circle.fill"
        default: return "calendar"
        }
    }
}
