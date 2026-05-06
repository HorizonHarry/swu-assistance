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
- [x] **Multi-role Authentication**: ปรับปรุง `AuthService` ให้รองรับทั้งบทบาทนิสิต (Student) และอาจารย์ (Professor)
- [x] **Professor Navigation**: สร้าง `ProfessorNavigationIsland` และระบบ Dynamic Routing ตาม Session
- [x] **Professor Dashboard**: ออกแบบ Bento UI สำหรับอาจารย์ (ตารางสอนวันนี้, ตารางสอนรายสัปดาห์, ปฏิทินสอบ)
- [x] **Classes Management**: ระบบดูรายชื่อนิสิตในคลาส (Class Roster) และระบบส่งข้อความประกาศ (Broadcast Message)
- [x] **Advanced Attendance Scanner**:
  - [x] ปรับปรุง UI Scanner รองรับ iPhone รุ่นใหม่ (Dynamic Island/Notch)
  - [x] พัฒนา `QRScannerLogic` เชื่อมต่อกล้องจริง (Live Camera Preview)
  - [x] ระบบตรวจจับ QR Code อัตโนมัติพร้อมระบบสั่น (Haptic Feedback)
  - [x] ระบบ Manual Check-in สำหรับกรณีที่ไม่สามารถสแกนได้
  - [x] หน้าแสดงรายการเช็คชื่อแบบขยายเต็มจอ (Infinitely Scrollable Content)
- [x] **Professor Identity**: หน้าโปรไฟล์อาจารย์พร้อม Staff Card ดีไซน์ Premium และปุ่ม Logout
- [x] **Privacy & Infrastructure**:
  - [x] ตั้งค่า `NSCameraUsageDescription` ใน Info.plist
  - [x] ปรับปรุง Data Models (`AttendanceRecord`) ให้รองรับ UUID Mapping (API-Ready)

---

## Phase 7: Supabase Backend Integration 🟢 (Completed)
- [x] **API Infrastructure**: สร้าง `APIConfig.swift` และ `Supabase.swift` สำหรับ Supabase client
- [x] **Database Schema**:
  - `profiles`: เก็บข้อมูลผู้ใช้ (Student/Professor) พร้อม `student_id` (string) และ `id` (uuid)
  - `attendance_records`: เก็บประวัติการเช็คชื่อ (`course_id`, `student_id`, `check_in_time`, `class_date`, `status`)
  - `courses`: รายวิชา พร้อม `enrollments(count)` join
  - `enrollments`: ความสัมพันธ์ระหว่างนิสิตและรายวิชา
- [x] **Real-time Attendance Persistence**:
  - เช็คชื่อจากแอป → INSERT เข้า `attendance_records` จริง
  - เปิด Scanner ใหม่ → FETCH จาก `attendance_records` ด้วย `class_date` filter
  - ข้อมูลคงอยู่ข้ามการปิด-เปิดแอป
- [x] **Date-Aware Fetching**: ใช้คอลัมน์ `class_date` (type: date) แทน timestamp range — แม่นยำกว่า timezone-safe
- [x] **Student UUID Resolution**: แปลง academic ID (เช่น `co66130010001`) → profile UUID ก่อน INSERT
- [x] **Attendance Count on Dashboard/Classes**: ดึงจำนวนนิสิตที่เช็คชื่อวันนี้จริงจาก DB แสดงบน Dashboard และ Classes list
- [x] **Student Attendance History**: นิสิตดูประวัติการเช็คชื่อตัวเองได้ใน Identity tab
- [x] **SupabaseDataService**: สร้าง service layer สำหรับ production data fetching
- [x] **RLS Fix**: `fix_attendance_rls.sql` — ปิด Row Level Security เพื่อให้ anon key เข้าถึงได้ (ก่อนผูก Supabase Auth)
- [x] **Error Handling**: แสดง error message จริงจาก Supabase ใน Toast แทนข้อความทั่วไป

---

## Phase 8: Supabase Auth & Polish 🔲 (Next)
- [ ] **Real Supabase Auth**: เชื่อมต่อ Login กับ Supabase Auth (Email/Password) แทน Mock
- [ ] **RLS Policies**: เปิด RLS คืนและตั้ง policy ที่เหมาะสมหลังผูก Supabase Auth
- [ ] **Real-time Sync**: ใช้ Supabase Realtime subscription อัปเดตหน้า Scanner อัตโนมัติเมื่อมีการสแกน
- [ ] **Export**: Export รายชื่อเช็คชื่อเป็น PDF/CSV
- [ ] **Future Date Guard**: ป้องกันการเช็คชื่อล่วงหน้า (validate ไม่ให้เลือกวันในอนาคต)
- [ ] **Offline Queue**: Queue การเช็คชื่อขณะออฟไลน์ แล้ว sync เมื่อมีสัญญาณ