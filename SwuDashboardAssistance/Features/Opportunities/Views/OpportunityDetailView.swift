import SwiftUI

public struct OpportunityDetailView: View {
    public let opportunity: Opportunity
    @ObservedObject public var viewModel: OpportunitiesViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showConfirm = false

    public init(opportunity: Opportunity, viewModel: OpportunitiesViewModel) {
        self.opportunity = opportunity
        self.viewModel = viewModel
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                hero
                eligibilityCard
                timelineCard
                descriptionCard

                if let msg = viewModel.lastActionMessage {
                    Text(msg)
                        .font(.caption)
                        .foregroundColor(msg.contains("สำเร็จ") ? SWUTheme.Colors.success : SWUTheme.Colors.destructive)
                        .padding(.horizontal, 4)
                }

                actions
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 110)
        }
        .navigationTitle("รายละเอียด")
        .navigationBarTitleDisplayMode(.inline)
        .withAmbientBackground()
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: {
                    Task { await viewModel.toggleFavorite(opportunity) }
                }) {
                    Image(systemName: viewModel.isFavorite(opportunity) ? "heart.fill" : "heart")
                        .foregroundColor(SWUTheme.Colors.primary)
                }
            }
        }
        .alert("ยืนยันการสมัคร?", isPresented: $showConfirm) {
            Button("ยกเลิก", role: .cancel) {}
            Button("ยืนยัน") {
                Task {
                    if await viewModel.apply(opportunity) {
                        let g = UINotificationFeedbackGenerator()
                        g.notificationOccurred(.success)
                    }
                }
            }
        } message: {
            Text("ระบบจะส่งใบสมัครไปยังหน่วยงานที่รับผิดชอบ")
        }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                StatusBadge(text: opportunity.type, backgroundColor: SWUTheme.Colors.primary.opacity(0.15), textColor: SWUTheme.Colors.primary)
                ForEach(opportunity.tags, id: \.self) { tag in
                    StatusBadge(text: tag)
                }
            }
            Text(opportunity.title)
                .font(.system(size: 24, weight: .bold))
            Text(opportunity.subtitle)
                .font(.subheadline)
                .foregroundColor(SWUTheme.Colors.mutedForeground)
        }
        .padding(.top, 10)
    }

    private var eligibilityCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("คุณสมบัติผู้สมัคร", systemImage: "checkmark.shield.fill")
                .font(.system(size: 15, weight: .semibold))
            VStack(spacing: 10) {
                eligibilityRow(
                    met: opportunity.requiredGPA == nil || (opportunity.requiredGPA ?? 0) <= 3.5,
                    label: opportunity.requiredGPA.map { "GPAX ≥ \(String(format: "%.2f", $0))" } ?? "ไม่จำกัดเกรด"
                )
                eligibilityRow(met: true, label: "นิสิตปัจจุบัน ม.ศรีนครินทรวิโรฒ")
                eligibilityRow(met: true, label: "ส่งเอกสารภายในกำหนด")
            }
        }
        .cardStyle()
    }

    private func eligibilityRow(met: Bool, label: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: met ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundColor(met ? SWUTheme.Colors.success : SWUTheme.Colors.destructive)
            Text(label)
                .font(.subheadline)
                .foregroundColor(SWUTheme.Colors.foreground)
            Spacer()
        }
    }

    private var timelineCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("ช่วงเวลาสำคัญ", systemImage: "calendar.badge.clock")
                .font(.system(size: 15, weight: .semibold))
            timelineRow(title: "เปิดรับสมัคร", date: "วันนี้", isPast: true)
            if let deadline = opportunity.deadline {
                timelineRow(title: "ปิดรับสมัคร", date: dateLabel(deadline), isPast: false, accent: true)
                timelineRow(title: "ประกาศผล", date: dateLabel(deadline.addingTimeInterval(86400 * 14)), isPast: false)
            }
        }
        .cardStyle()
    }

    private func timelineRow(title: String, date: String, isPast: Bool, accent: Bool = false) -> some View {
        HStack(spacing: 10) {
            Circle()
                .fill(accent ? SWUTheme.Colors.primary : (isPast ? SWUTheme.Colors.success : SWUTheme.Colors.mutedForeground))
                .frame(width: 10, height: 10)
            Text(title)
                .font(.subheadline.weight(.medium))
            Spacer()
            Text(date)
                .font(.caption)
                .foregroundColor(SWUTheme.Colors.mutedForeground)
        }
    }

    private var descriptionCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("รายละเอียดเพิ่มเติม", systemImage: "text.alignleft")
                .font(.system(size: 15, weight: .semibold))
            Text("โอกาสนี้เป็นส่วนหนึ่งของโครงการพัฒนาศักยภาพนิสิต มุ่งเน้นการเสริมสร้างประสบการณ์ ทักษะวิชาการและภาษา เหมาะสำหรับนิสิตที่ต้องการก้าวสู่เวทีระดับนานาชาติ")
                .font(.subheadline)
                .foregroundColor(SWUTheme.Colors.mutedForeground)
        }
        .cardStyle()
    }

    private var actions: some View {
        HStack(spacing: 12) {
            ShareLink(item: "SWU Opportunity: \(opportunity.title)") {
                HStack {
                    Image(systemName: "square.and.arrow.up")
                    Text("แชร์")
                }
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(SWUTheme.Colors.foreground)
                .frame(maxWidth: .infinity)
                .padding()
                .background(SWUTheme.Colors.muted)
                .cornerRadius(SWUTheme.Layout.radius)
            }

            Button(action: { showConfirm = true }) {
                HStack {
                    if viewModel.actionInProgress {
                        ProgressView().tint(.white)
                    } else {
                        Image(systemName: viewModel.hasApplied(opportunity) ? "checkmark.circle.fill" : "paperplane.fill")
                    }
                    Text(viewModel.hasApplied(opportunity) ? "สมัครแล้ว" : "สมัครเลย")
                }
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(SWUTheme.Colors.primaryForeground)
                .frame(maxWidth: .infinity)
                .padding()
                .background(viewModel.hasApplied(opportunity) ? SWUTheme.Colors.success : SWUTheme.Colors.primary)
                .cornerRadius(SWUTheme.Layout.radius)
            }
            .disabled(viewModel.hasApplied(opportunity) || viewModel.actionInProgress)
        }
    }

    private func dateLabel(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "d MMM yyyy"
        return f.string(from: date)
    }
}
