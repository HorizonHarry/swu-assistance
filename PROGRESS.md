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