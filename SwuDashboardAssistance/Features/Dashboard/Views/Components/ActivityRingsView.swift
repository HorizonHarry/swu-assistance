import SwiftUI

public struct ActivityRingsView: View {
    public let mandatory: Double
    public let elective: Double
    public let targetHours: Double = 30.0
    
    public init(mandatory: Double, elective: Double) {
        self.mandatory = mandatory
        self.elective = elective
    }
    
    public var body: some View {
        HStack(spacing: 20) {
            // Activity Rings
            HStack(spacing: 16) {
                // Mandatory Ring
                VStack {
                    ZStack {
                        Circle()
                            .stroke(SWUTheme.Colors.muted, lineWidth: 8)
                        Circle()
                            .trim(from: 0, to: CGFloat(min(mandatory / targetHours, 1.0)))
                            .stroke(SWUTheme.Colors.primary, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                        
                        Text("\(Int(mandatory))")
                            .font(.headline.bold())
                            .foregroundColor(SWUTheme.Colors.foreground)
                    }
                    .frame(width: 65, height: 65)
                    
                    Text("บังคับ")
                        .font(.caption)
                        .foregroundColor(SWUTheme.Colors.mutedForeground)
                }
                
                // Elective Ring
                VStack {
                    ZStack {
                        Circle()
                            .stroke(SWUTheme.Colors.muted, lineWidth: 8)
                        Circle()
                            .trim(from: 0, to: CGFloat(min(elective / targetHours, 1.0)))
                            .stroke(Color.orange, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                        
                        Text("\(Int(elective))")
                            .font(.headline.bold())
                            .foregroundColor(SWUTheme.Colors.foreground)
                    }
                    .frame(width: 65, height: 65)
                    
                    Text("เลือก")
                        .font(.caption)
                        .foregroundColor(SWUTheme.Colors.mutedForeground)
                }
            }
            
            // Text Details
            VStack(alignment: .leading, spacing: 6) {
                Text("กิจกรรมบัวศรี")
                    .font(.headline)
                    .foregroundColor(SWUTheme.Colors.foreground)
                
                if mandatory >= targetHours {
                    Text("🎉 ครบถ้วนแล้ว!")
                        .font(.caption)
                        .foregroundColor(.green)
                } else {
                    Text("คุณต้องเก็บอีก \(Int(targetHours - mandatory)) ชม. สำหรับชั่วโมงบังคับก่อนยื่นจบ")
                        .font(.caption)
                        .foregroundColor(SWUTheme.Colors.mutedForeground)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 0)
        }
        .cardStyle()
    }
}
