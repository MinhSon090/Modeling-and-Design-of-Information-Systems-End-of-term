-- ==========================================================================================
-- FILE: add_new_student.sql
-- DESCRIPTION: Add multiple student accounts at once
-- HOW TO USE:
--   1. Add user data in section "THÊM USERS"
--   2. Add student data in section "THÊM STUDENTS"
--   3. Execute (F5)
-- ==========================================================================================

USE SIS_DB;
GO

-- ==========================================
-- HƯỚNG DẪN THÊMSINHVIÊN
-- ==========================================
-- Khoa (Department ID):
--   1 = Công nghệ thông tin (IT)
--   2 = Quản trị kinh doanh (Business)
--   3 = Kỹ thuật (Engineering)
--   4 = Nghệ thuật (Arts)
--
-- Mật khẩu mặc định: email + '123456'
-- Ví dụ: 'nam.le@student.edu.vn123456'
--
-- Nhận xét: Có thể thêm 100-200 sinh viên một lần, chỉ cần copy-paste thêm dòng
-- ==========================================================================================

-- ==========================================
-- PHẦN 1: NHẬP DỮ LIỆU SINH VIÊN
-- ==========================================
-- Nhập danh sách sinh viên vào bảng tạm thời. Bạn chỉ cần thêm dữ liệu ở đây!

IF OBJECT_ID('tempdb..#TempStudents') IS NOT NULL DROP TABLE #TempStudents;
CREATE TABLE #TempStudents (
    name NVARCHAR(100),
    email NVARCHAR(100),
    phone NVARCHAR(20),
    date_of_birth DATE,
    enrollment_year INT,
    gpa DECIMAL(3,2),
    department_id INT,
    created_at DATETIME
);

INSERT INTO #TempStudents (name, email, phone, date_of_birth, enrollment_year, gpa, department_id, created_at) VALUES
(N'Trần Quốc Hùng',  'hung.tran2@student.edu.vn',    '0911111111', '2005-05-12', 2026, 3.20, 1, '2026-02-01 07:00:00'),
(N'Nguyễn Mỹ Linh',  'mylinh.nguyen2@student.edu.vn', '0912222222', '2005-08-25', 2026, 3.65, 1, '2026-02-01 07:30:00'),
(N'Đỗ Quốc Tuấn',    'quoctuan.do2@student.edu.vn',   '0913333333', '2004-11-03', 2025, 2.90, 2, '2026-02-02 08:00:00'),
(N'Vũ Hoàng Mai',    'hoangmai.vu2@student.edu.vn',   '0914444444', '2005-03-17', 2026, 3.80, 1, '2026-02-02 08:30:00'),
(N'Hoàng Minh Đức',  'minhduc.hoang2@student.edu.vn', '0915555555', '2004-07-30', 2025, 3.10, 2, '2026-02-03 09:00:00'),
(N'Phạm Hương Giang','huong.pham2@student.edu.vn',   '0916666666', '2005-12-15', 2026, 3.45, 3, '2026-02-03 10:00:00'),
(N'Nguyễn Công An',  'cong.an2@student.edu.vn',       '0917777777', '2005-09-20', 2026, 3.30, 4, '2026-02-03 11:00:00'),
(N'Lê Thanh Bích',   'thanh.bich2@student.edu.vn',    '0918888888', '2005-11-10', 2026, 3.55, 4, '2026-02-03 12:00:00'),
(N'Phan Chí Long',   'chi.long2@student.edu.vn',      '0919999999', '2005-10-25', 2026, 3.70, 4, '2026-02-03 13:00:00');

-- ==========================================
-- PHẦN 2: TỰ ĐỘNG PHÂN BỔ DỮ LIỆU
-- ==========================================

-- 1. Thêm vào bảng users (Bỏ qua email/username trùng lặp nếu có)
INSERT INTO users (username, password, role, is_active, created_at)
SELECT t.email, '$2b$10$defaultHashValue', 'student', 1, t.created_at
FROM #TempStudents t
WHERE NOT EXISTS (SELECT 1 FROM users u WHERE u.username = t.email);

-- 2. Thêm vào bảng students
INSERT INTO students (name, email, phone, date_of_birth, enrollment_year, gpa, user_id, department_id, created_at)
SELECT t.name, t.email, t.phone, t.date_of_birth, t.enrollment_year, t.gpa, u.user_id, t.department_id, t.created_at
FROM #TempStudents t
JOIN users u ON t.email = u.username
WHERE NOT EXISTS (SELECT 1 FROM students s WHERE s.email = t.email);
--WHERE NOT EXISTS (SELECT 1 FROM students s WHERE s.email = t.email);

-- Xóa bảng tạm
DROP TABLE #TempStudents;

GO

PRINT '✅ Added students successfully!';

-- ==========================================
-- XEMSINH VIÊN VỪA THÊM
-- ==========================================
SELECT TOP 10 s.student_id, s.name, s.email, s.phone, s.enrollment_year, s.gpa, d.department_name, u.is_active
FROM students s
JOIN departments d ON s.department_id = d.department_id
JOIN users u ON s.user_id = u.user_id
ORDER BY s.student_id DESC;
