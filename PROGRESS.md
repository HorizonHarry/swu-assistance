# SWU Dashboard Assistance - Progress Tracker

## Phase 1: วางรากฐาน Data Layer และระบบ Auth 🟢 (Completed)
- [x] **`SWUDataServiceProtocol` และ `MockDataStore`**: เปลี่ยนเป็น `async throws` เพื่อรองรับ Asynchronous จริงๆ
- [x] **จำลอง Network**: เพิ่ม `Task.sleep` (300-1200ms) และระบบสุ่ม Error (Failure Rate 5%) ใน `MockDataStore`
- [x] **เพิ่ม Models ใหม่**: `Booking`, `Application`, `AppNotification`, `Announcement`
- [x] **ระบบ Error**: สร้าง `SWUAPIError` พร้อมคำอธิบายภาษาไทย
- [x] **ระบบ Authentication**:
  - สร้าง `AuthSession` และ `AuthService`
  - ตรวจสอบรูปแบบ BuaSri ID ด้วย Regex
  - จัดเก็บ Token ด้วย `KeychainStore` (Security Framework)
  - เพิ่มระบบ Biometric Login (`LocalAuthentication`)
- [x] **UI Updates (`LoginView`)**:
  - ปรับไปใช้ `Task` รองรับ `async/await`
  - เพิ่ม Toggle "จดจำฉันในครั้งต่อไป"
  - เพิ่มปุ่มเข้าสู่ระบบด้วย Face ID (ซ่อนไว้จนกว่าจะเปิดใน Settings)

---

## Phase 2: อัปเกรด Dashboard 🟢 (Completed)
- [x] อัปเดต `DashboardViewModel` ให้ดึงข้อมูลผ่าน `async throws`
- [x] จัดการ State: Loading (โชว์ Shimmer) / Success / Error
- [x] เพิ่ม Pull-to-refresh (`.refreshable`) ให้กับ `DashboardView`
- [x] เปลี่ยนไปดึงข้อมูลจริงจาก `SWUDataServiceProtocol` สำหรับ Cards ต่างๆ ที่มีอยู่แล้ว
- [x] อัปเดต `SpacesViewModel`, `OpportunitiesViewModel` และแก้ Build Error (`async` call in a function that does not support concurrency) ครอบคลุมทั้งโปรเจกต์

---

## Phase 3: เติมเต็ม Identity Tab 🟢 (Completed)
- [x] ประกอบร่างหน้า `IdentityView` และใช้งาน `StudentCardView` เดิมที่มีอยู่
- [x] สร้าง Header: Avatar, รูป QR Code รหัสนิสิต
- [x] สร้างรายการ "My Bookings" และ "My Applications"
- [x] สร้างหน้า Settings (เปิด/ปิด Face ID, Dark Mode, เปลี่ยนภาษา)
- [x] เพิ่มปุ่ม Log Out พร้อม Alert ยืนยัน

---

## Phase 4: สร้างฟีเจอร์ Spaces, Opportunities และ Notifications 🟢 (Completed)
- [x] **Spaces**: ระบบจองห้อง, Filter, หน้า Detail, กราฟความหนาแน่น
- [x] **Opportunities**: หน้า Detail, ระบบกดสมัคร/บันทึกเป็น Favorite
- [x] **Notifications**: หน้าจอแจ้งเตือน และ Local Notification ล่วงหน้า 30 นาที

---

## Phase 5: Design System, UX Polish และ Tests ⚪️ (Pending)
- [ ] สร้างระบบ `ToastCenter` แจ้งเตือนแบบ Popup (Snackbar)
- [ ] อัปเดต Color Palette รองรับ Dark Mode
- [ ] สร้าง `ErrorStateView` สำเร็จรูปสำหรับทุกหน้า
- [ ] เขียน Unit Tests ขั้นพื้นฐาน

---

## Phase 6: Professor Mode & Attendance System 🟢 (Completed)

- [x] Multi-role Authentication & Identity
- Dual-Role Logic: Refactored AuthService and UserRepository to support both Student and Professor roles.
- Professor Profiles: Implemented a new data layer for professors, including name, faculty, department, and teaching assignments.
- Dynamic Routing: Updated ContentView to switch between MainNavigationIsland (Student) and ProfessorNavigationIsland (Professor) based on the authenticated session.

- [x] Enhanced Professor Dashboard
- Bento UI Architecture: Replicated the premium student dashboard aesthetic using a responsive ScrollView and Bento-box widgets.
- Dynamic Widgets:
  - Today's Classes: Real-time list of current and upcoming teaching sessions.
  - Weekly Schedule: Interactive horizontal strip showing the weekly teaching load.
  - Exam Calendar: Dedicated widget for tracking planned examination dates.
  - Quick Actions: Integrated "Add New Class" functionality.

- [x] "Classes" Management & Broadcast System
- Navigation Extension: Added a dedicated Classes tab to the professor’s navigation dock.
- Class Roster: Detailed view for every course taught, listing all enrolled students with search/filter readiness.
- Broadcast Feature: Implemented a megaphone-triggered messaging system. Professors can now send immediate text notifications to all students in a specific class, integrated with the app's ToastCenter for success feedback.

- [x] Advanced QR Attendance Scanner
- UI Restructuring: Fixed top area overflow for modern iPhone displays (Safe Area optimization).
- Ergonomic Layout: Moved the course selection dropdown directly below the scanner for one-handed operation.
- Attendance Tracking & Architecture:
  - Implemented `AttendanceViewModel` for **class-specific attendance separation**.
  - Enlarged the recent attendance display box for better readability.
  - Data sorting: Automatic sorting by **Student ID (Smallest number first)**.
- Manual Check-in: Replaced simulator logic with a functional manual check-in sheet for professors.

- [x] Privacy & Infrastructure
- Permissions: Configured NSCameraUsageDescription in the project's Info.plist.
- Data Models: Standardized `CourseSession` and `AttendanceRecord` to be **API-ready** with UUID mapping.
- Professor Profile: Implemented a dedicated `ProfessorIdentityView` with Staff Card and logout functionality.

---

## Phase 7: Backend Integration & Live Data 🚀 (Planned)

1. **API Service Layer**
- Implement `APIService` to handle networking calls using `Combine` or `Async/Await`.
- Define endpoint endpoints for `POST /attendance` and `GET /roster/{courseId}`.

2. **Persistence & Synchronization**
- Integrate a database (Firebase/Supabase or REST API).
- Implement offline caching for attendance scans to ensure data isn't lost during poor connectivity.

3. **Live Student Updates**
- Connect the Student App to receive real-time notifications when a Professor broadcasts a message or records attendance.

---

### UI Color System

- Primary Blue: #3B5BDB
- Dark Navy: #1B2A6B
- Page Background: #F0F4FF
- Card Background (default): #FFFFFF
- Card Background (accent/tinted): #EBF1FF
- Card Border: #D4DCF7
- Tinted Border: #C2D0F8

- Text Primary: #1B2A6B
- Text Secondary: #6B7CB5
- Text On Blue (light): #EBF1FF
- Text On Blue (muted): #93B8FF
- Text On Blue (subtle): #C2D0F8

- Announcement Banner: background #3B5BDB, title #FFFFFF, tag #93B8FF, description #C2D0F8
- Badge / Pill (active state): background #3B5BDB, text #EBF1FF
- Badge / Pill (soft state): background #EBF1FF, text #3B5BDB
- Dark Card (e.g. Activity): background #1B2A6B, label #93B8FF
- Tab Bar Active: background #3B5BDB, icon #FFFFFF
- Tab Bar Inactive: icon #B0BAD9
- Accent Link / Label: #3B5BDB
- Notification Dot: background #3B5BDB, border #F0F4FF

- Class Bar Colors:
  - Primary subject: #3B5BDB
  - Secondary subject: #7C3AED
- Secondary Badge (purple): background #F0EBFF, text #7C3AED

- Border Radius: 14px (cards), 12px (list items), 20px (pills/badges), 10px (icon boxes)
- Font Weight: 700 (headings/numbers), 600 (names/labels), 500 (buttons), 400 (body/time)