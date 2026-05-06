-- ============================================================
-- Fix: Allow attendance_records INSERT/SELECT via anon key
-- Run this in Supabase Dashboard > SQL Editor
-- ============================================================

-- Option 1 (Recommended for now): Disable RLS on attendance_records
-- This lets any request with the anon key read/write freely.
ALTER TABLE attendance_records DISABLE ROW LEVEL SECURITY;

-- Also disable on profiles and enrollments so roster fetch works too
ALTER TABLE profiles DISABLE ROW LEVEL SECURITY;
ALTER TABLE enrollments DISABLE ROW LEVEL SECURITY;
ALTER TABLE courses DISABLE ROW LEVEL SECURITY;

-- ============================================================
-- Option 2 (More secure): Keep RLS enabled but add open policies
-- Uncomment below if you prefer to keep RLS on
-- ============================================================

-- ALTER TABLE attendance_records ENABLE ROW LEVEL SECURITY;
-- DROP POLICY IF EXISTS "allow_all_attendance" ON attendance_records;
-- CREATE POLICY "allow_all_attendance"
--   ON attendance_records
--   FOR ALL
--   USING (true)
--   WITH CHECK (true);

-- ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
-- DROP POLICY IF EXISTS "allow_all_profiles" ON profiles;
-- CREATE POLICY "allow_all_profiles"
--   ON profiles
--   FOR ALL
--   USING (true)
--   WITH CHECK (true);

-- ALTER TABLE enrollments ENABLE ROW LEVEL SECURITY;
-- DROP POLICY IF EXISTS "allow_all_enrollments" ON enrollments;
-- CREATE POLICY "allow_all_enrollments"
--   ON enrollments
--   FOR ALL
--   USING (true)
--   WITH CHECK (true);

-- ALTER TABLE courses ENABLE ROW LEVEL SECURITY;
-- DROP POLICY IF EXISTS "allow_all_courses" ON courses;
-- CREATE POLICY "allow_all_courses"
--   ON courses
--   FOR ALL
--   USING (true)
--   WITH CHECK (true);
