import SwiftUI
import MapKit
import Charts

public struct FacilityDetailView: View {
    public let facility: Facility
    @ObservedObject public var viewModel: SpacesViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showBookingSheet = false
    @State private var cameraPosition: MapCameraPosition

    public init(facility: Facility, viewModel: SpacesViewModel) {
        self.facility = facility
        self.viewModel = viewModel
        _cameraPosition = State(initialValue: .region(MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: facility.latitude, longitude: facility.longitude),
            span: MKCoordinateSpan(latitudeDelta: 0.005, longitudeDelta: 0.005)
        )))
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                heroSection
                densityCard
                descriptionCard
                amenitiesCard
                mapCard
                actionsRow
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 110)
        }
        .navigationTitle(facility.name)
        .navigationBarTitleDisplayMode(.inline)
        .withAmbientBackground()
        .sheet(isPresented: $showBookingSheet) {
            BookingSheet(facility: facility, viewModel: viewModel) {
                dismiss()
            }
        }
    }

    private var heroSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                StatusBadge(text: facility.campus, backgroundColor: SWUTheme.Colors.primary.opacity(0.15), textColor: SWUTheme.Colors.primary)
                StatusBadge(text: facility.category, backgroundColor: SWUTheme.Colors.muted, textColor: SWUTheme.Colors.foreground)
                if facility.isFree {
                    StatusBadge(text: "Free", backgroundColor: SWUTheme.Colors.success.opacity(0.15), textColor: SWUTheme.Colors.success)
                }
            }
            Text(facility.name)
                .font(.system(size: 26, weight: .bold))
                .foregroundColor(SWUTheme.Colors.foreground)
            Text(facility.location)
                .font(.subheadline)
                .foregroundColor(SWUTheme.Colors.mutedForeground)
        }
        .padding(.top, 10)
    }

    private var densityCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "person.3.fill").foregroundColor(densityColor)
                Text("ความหนาแน่นปัจจุบัน")
                    .font(.system(size: 15, weight: .semibold))
                Spacer()
                Text("\(facility.density)%")
                    .font(.title3.bold())
                    .foregroundColor(densityColor)
            }
            
            // Mock Data for the chart (last 12 hours)
            let mockData: [(time: String, value: Int)] = (0..<12).map { i in
                let hour = Calendar.current.component(.hour, from: Date().addingTimeInterval(TimeInterval(-3600 * (11 - i))))
                let label = String(format: "%02d:00", hour)
                // Generate a smooth curve ending at the current density
                let noise = Int.random(in: -10...10)
                var val = facility.density + noise - (11 - i) * 2
                if i == 11 { val = facility.density } // exact current density for the last point
                val = max(0, min(100, val))
                return (time: label, value: val)
            }
            
            Chart {
                ForEach(mockData, id: \.time) { item in
                    LineMark(
                        x: .value("Time", item.time),
                        y: .value("Density", item.value)
                    )
                    .foregroundStyle(densityColor.gradient)
                    .interpolationMethod(.catmullRom)
                    
                    AreaMark(
                        x: .value("Time", item.time),
                        y: .value("Density", item.value)
                    )
                    .foregroundStyle(LinearGradient(
                        colors: [densityColor.opacity(0.3), densityColor.opacity(0.0)],
                        startPoint: .top,
                        endPoint: .bottom
                    ))
                    .interpolationMethod(.catmullRom)
                }
            }
            .frame(height: 150)
            .chartYScale(domain: 0...100)
            .chartXAxis {
                AxisMarks(values: .stride(by: 3))
            }

            Text(densityLabel)
                .font(.caption)
                .foregroundColor(SWUTheme.Colors.mutedForeground)
        }
        .cardStyle()
    }

    private var descriptionCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("รายละเอียด", systemImage: "info.circle.fill")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(SWUTheme.Colors.foreground)
            Text(facility.description)
                .font(.subheadline)
                .foregroundColor(SWUTheme.Colors.mutedForeground)
        }
        .cardStyle()
    }

    private var amenitiesCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("สิ่งอำนวยความสะดวก", systemImage: "sparkles")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(SWUTheme.Colors.foreground)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                amenity(icon: "wifi", label: "Wi-Fi ฟรี")
                amenity(icon: "bolt.fill", label: "ปลั๊กไฟ")
                amenity(icon: "snowflake", label: "แอร์")
                amenity(icon: "cup.and.saucer.fill", label: "เครื่องดื่ม")
            }
        }
        .cardStyle()
    }

    private func amenity(icon: String, label: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(SWUTheme.Colors.primary)
                .frame(width: 20)
            Text(label)
                .font(.caption)
                .foregroundColor(SWUTheme.Colors.foreground)
            Spacer()
        }
        .padding(10)
        .background(SWUTheme.Colors.muted)
        .cornerRadius(10)
    }

    private var mapCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("ที่ตั้ง", systemImage: "mappin.and.ellipse")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(SWUTheme.Colors.foreground)
            Map(position: $cameraPosition) {
                Marker(facility.name, coordinate: CLLocationCoordinate2D(latitude: facility.latitude, longitude: facility.longitude))
                    .tint(SWUTheme.Colors.primary)
            }
            .frame(height: 200)
            .cornerRadius(12)
        }
        .cardStyle()
    }

    private var actionsRow: some View {
        HStack(spacing: 12) {
            Button(action: openInMaps) {
                HStack {
                    Image(systemName: "location.fill")
                    Text("เส้นทาง")
                }
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(SWUTheme.Colors.foreground)
                .frame(maxWidth: .infinity)
                .padding()
                .background(SWUTheme.Colors.muted)
                .cornerRadius(SWUTheme.Layout.radius)
            }

            if facility.isBookable {
                Button(action: { showBookingSheet = true }) {
                    HStack {
                        Image(systemName: "calendar.badge.plus")
                        Text("จองห้อง")
                    }
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(SWUTheme.Colors.primaryForeground)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(SWUTheme.Colors.primary)
                    .cornerRadius(SWUTheme.Layout.radius)
                }
            }
        }
    }

    private func openInMaps() {
        let coordinate = CLLocationCoordinate2D(latitude: facility.latitude, longitude: facility.longitude)
        let placemark = MKPlacemark(coordinate: coordinate)
        let mapItem = MKMapItem(placemark: placemark)
        mapItem.name = facility.name
        mapItem.openInMaps(launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeWalking])
    }

    private var densityColor: Color {
        switch facility.density {
        case 0..<40: return SWUTheme.Colors.success
        case 40..<75: return SWUTheme.Colors.warning
        default: return SWUTheme.Colors.destructive
        }
    }

    private var densityLabel: String {
        switch facility.density {
        case 0..<40: return "บรรยากาศโล่ง มีที่นั่งมาก"
        case 40..<75: return "เริ่มมีคนใช้งาน ยังมีที่ว่าง"
        default: return "ค่อนข้างเต็ม แนะนำหาที่อื่น"
        }
    }
}

// MARK: - Booking Sheet

struct BookingSheet: View {
    let facility: Facility
    @ObservedObject var viewModel: SpacesViewModel
    var onBooked: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var selectedDate: Date = Calendar.current.startOfDay(for: Date())
    @State private var selectedSlotIndex: Int = 0

    private let durationHours: [Int] = [1, 2, 3]
    @State private var selectedDuration: Int = 1

    private var availableSlots: [Date] {
        let calendar = Calendar.current
        return (8...20).compactMap { hour in
            calendar.date(bySettingHour: hour, minute: 0, second: 0, of: selectedDate)
        }
    }
    
    // Mock unavailability deterministically based on date, hour and facility id
    private func isSlotAvailable(_ date: Date) -> Bool {
        let hour = Calendar.current.component(.hour, from: date)
        
        // If the slot is in the past (before current hour today), it's unavailable
        if date < Date().addingTimeInterval(-3600) {
            return false
        }
        
        // Mock some slots as full
        let hash = abs(facility.name.hashValue + hour + Calendar.current.component(.day, from: date))
        return hash % 4 != 0
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(facility.name).font(.title3.bold())
                        Text(facility.location).font(.caption).foregroundColor(SWUTheme.Colors.mutedForeground)
                    }

                    DatePicker("วันที่", selection: $selectedDate, in: Date()..., displayedComponents: .date)
                        .datePickerStyle(.compact)
                        .padding()
                        .background(SWUTheme.Colors.muted)
                        .cornerRadius(SWUTheme.Layout.radius)
                        .onChange(of: selectedDate) { _ in
                            setDefaultSlot()
                        }

                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("เลือกเวลาเริ่ม").font(.system(size: 15, weight: .semibold))
                            Spacer()
                            HStack(spacing: 4) {
                                Circle().fill(SWUTheme.Colors.destructive).frame(width: 6, height: 6)
                                Text("เต็ม").font(.caption).foregroundColor(SWUTheme.Colors.mutedForeground)
                            }
                        }
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 8) {
                            ForEach(Array(availableSlots.enumerated()), id: \.offset) { idx, slot in
                                let available = isSlotAvailable(slot)
                                Button(action: { selectedSlotIndex = idx }) {
                                    VStack(spacing: 2) {
                                        Text(timeLabel(slot))
                                            .font(.caption.weight(.semibold))
                                            .strikethrough(!available)
                                        if !available {
                                            Text("เต็ม")
                                                .font(.system(size: 8, weight: .bold))
                                                .foregroundColor(SWUTheme.Colors.destructive)
                                        }
                                    }
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 44) // Fixed height to keep grid even
                                    .background(selectedSlotIndex == idx ? SWUTheme.Colors.primary : (available ? SWUTheme.Colors.muted : SWUTheme.Colors.border.opacity(0.3)))
                                    .foregroundColor(selectedSlotIndex == idx ? SWUTheme.Colors.primaryForeground : (available ? SWUTheme.Colors.foreground : SWUTheme.Colors.mutedForeground))
                                    .cornerRadius(10)
                                }
                                .buttonStyle(.plain)
                                .disabled(!available)
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("ระยะเวลา (ชั่วโมง)").font(.system(size: 15, weight: .semibold))
                        HStack(spacing: 8) {
                            ForEach(durationHours, id: \.self) { h in
                                Button(action: { selectedDuration = h }) {
                                    Text("\(h) ชม.")
                                        .font(.subheadline.weight(.semibold))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(selectedDuration == h ? SWUTheme.Colors.primary : SWUTheme.Colors.muted)
                                        .foregroundColor(selectedDuration == h ? SWUTheme.Colors.primaryForeground : SWUTheme.Colors.foreground)
                                        .cornerRadius(SWUTheme.Layout.radius)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    if let msg = viewModel.lastBookingMessage {
                        Text(msg)
                            .font(.caption)
                            .foregroundColor(msg.contains("สำเร็จ") ? SWUTheme.Colors.success : SWUTheme.Colors.destructive)
                    }

                    Button(action: confirmBooking) {
                        HStack {
                            if viewModel.bookingInProgress {
                                ProgressView().tint(.white)
                            } else {
                                Image(systemName: "checkmark.circle.fill")
                            }
                            Text(viewModel.bookingInProgress ? "กำลังจอง..." : "ยืนยันการจอง")
                        }
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(SWUTheme.Colors.primaryForeground)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(isBookingValid() ? SWUTheme.Colors.primary : SWUTheme.Colors.muted)
                        .foregroundColor(isBookingValid() ? SWUTheme.Colors.primaryForeground : SWUTheme.Colors.mutedForeground)
                        .cornerRadius(SWUTheme.Layout.radius)
                    }
                    .disabled(!isBookingValid() || viewModel.bookingInProgress)
                }
                .padding(20)
            }
            .navigationTitle("จองห้อง")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("ยกเลิก") { dismiss() }
                }
            }
            .onAppear {
                setDefaultSlot()
            }
        }
    }
    
    private func setDefaultSlot() {
        if let firstAvailable = availableSlots.enumerated().first(where: { isSlotAvailable($0.element) }) {
            selectedSlotIndex = firstAvailable.offset
        } else {
            selectedSlotIndex = -1 // All full
        }
    }
    
    private func isBookingValid() -> Bool {
        if selectedSlotIndex < 0 || selectedSlotIndex >= availableSlots.count { return false }
        
        // Ensure that all slots in the duration are available
        for i in 0..<selectedDuration {
            let checkIndex = selectedSlotIndex + i
            if checkIndex >= availableSlots.count { return false }
            let slot = availableSlots[checkIndex]
            if !isSlotAvailable(slot) { return false }
        }
        return true
    }

    private func timeLabel(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f.string(from: date)
    }

    private func confirmBooking() {
        guard isBookingValid() else { return }
        let start = availableSlots[selectedSlotIndex]
        let end = Calendar.current.date(byAdding: .hour, value: selectedDuration, to: start) ?? start
        let slot = BookingSlot(startTime: start, endTime: end)
        Task {
            if let _ = await viewModel.bookFacility(facility, slot: slot) {
                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(.success)
                
                try? await Task.sleep(nanoseconds: 500_000_000)
                dismiss()
                onBooked()
            }
        }
    }
}
