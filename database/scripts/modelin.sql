phDECLARE @Sql NVARCHAR(MAX) = '';
SELECT @Sql += 'ALTER TABLE ' + QUOTENAME(OBJECT_SCHEMA_NAME(parent_object_id)) + '.' + QUOTENAME(OBJECT_NAME(parent_object_id)) + ' DROP CONSTRAINT ' + QUOTENAME(name) + ';'
FROM sys.foreign_keys
WHERE OBJECT_NAME(referenced_object_id) IN (
    'users', 'departments', 'semesters', 'teachers', 'students', 'courses', 'enrollments', 'payments'
);
EXEC sp_executesql @Sql;
GO

IF OBJECT_ID('cloudfiles',          'U') IS NOT NULL DROP TABLE cloudfiles;
IF OBJECT_ID('tuition_invoices',    'U') IS NOT NULL DROP TABLE tuition_invoices;
IF OBJECT_ID('gpa_records',         'U') IS NOT NULL DROP TABLE gpa_records;
IF OBJECT_ID('grade_components',    'U') IS NOT NULL DROP TABLE grade_components;
IF OBJECT_ID('attendance',          'U') IS NOT NULL DROP TABLE attendance;
IF OBJECT_ID('course_sessions',     'U') IS NOT NULL DROP TABLE course_sessions;
IF OBJECT_ID('enrollment_requests', 'U') IS NOT NULL DROP TABLE enrollment_requests;
IF OBJECT_ID('login_logs',          'U') IS NOT NULL DROP TABLE login_logs;
IF OBJECT_ID('user_sessions',       'U') IS NOT NULL DROP TABLE user_sessions;

IF OBJECT_ID('payments',    'U') IS NOT NULL DROP TABLE payments;
IF OBJECT_ID('enrollments', 'U') IS NOT NULL DROP TABLE enrollments;
IF OBJECT_ID('courses',     'U') IS NOT NULL DROP TABLE courses;
IF OBJECT_ID('students',    'U') IS NOT NULL DROP TABLE students;
IF OBJECT_ID('teachers',    'U') IS NOT NULL DROP TABLE teachers;
IF OBJECT_ID('semesters',   'U') IS NOT NULL DROP TABLE semesters;
IF OBJECT_ID('departments', 'U') IS NOT NULL DROP TABLE departments;
IF OBJECT_ID('users',       'U') IS NOT NULL DROP TABLE users;
GO

CREATE TABLE users (
    user_id    INT IDENTITY(1,1) PRIMARY KEY,
    username   VARCHAR(100) NOT NULL,
    password   VARCHAR(255) NOT NULL,
    role       VARCHAR(50)  NOT NULL,
    created_at DATETIME     DEFAULT GETDATE(),
    is_active  BIT          DEFAULT 1
);
GO

CREATE TABLE departments (
    department_id   INT IDENTITY(1,1) PRIMARY KEY,
    department_name NVARCHAR(150) NOT NULL,
    description     NVARCHAR(MAX),
    created_at      DATETIME DEFAULT GETDATE()
);
GO

CREATE TABLE semesters (
    semester_id INT IDENTITY(1,1) PRIMARY KEY,
    name        NVARCHAR(100) NOT NULL,
    start_date  DATE          NOT NULL,
    end_date    DATE          NOT NULL,
    status      VARCHAR(50)   NOT NULL,
    created_at  DATETIME DEFAULT GETDATE()
);
GO

CREATE TABLE teachers (
    teacher_id    INT IDENTITY(1,1) PRIMARY KEY,
    name          NVARCHAR(150) NOT NULL,
    email         VARCHAR(150)  NOT NULL UNIQUE,
    phone         VARCHAR(20),
    user_id       INT NOT NULL REFERENCES users(user_id),
    department_id INT NOT NULL REFERENCES departments(department_id),
    created_at    DATETIME DEFAULT GETDATE()
);
GO

CREATE TABLE students (
    student_id      INT IDENTITY(1,1) PRIMARY KEY,
    name            NVARCHAR(150) NOT NULL,
    email           VARCHAR(150)  NOT NULL UNIQUE,
    phone           VARCHAR(20),
    date_of_birth   DATE,
    enrollment_year INT,
    gpa             FLOAT,
    user_id         INT NOT NULL REFERENCES users(user_id),
    department_id   INT NOT NULL REFERENCES departments(department_id),
    created_at      DATETIME DEFAULT GETDATE()
);
GO

CREATE TABLE courses (
    course_id     INT IDENTITY(1,1) PRIMARY KEY,
    course_name   NVARCHAR(200) NOT NULL,
    description   NVARCHAR(MAX),
    credits       INT           NOT NULL,
    teacher_id    INT NOT NULL REFERENCES teachers(teacher_id),
    department_id INT NOT NULL REFERENCES departments(department_id),
    semester_id   INT NOT NULL REFERENCES semesters(semester_id),
    created_at    DATETIME DEFAULT GETDATE()
);
GO

CREATE TABLE enrollments (
    enroll_id     INT IDENTITY(1,1) PRIMARY KEY,
    student_id    INT         NOT NULL REFERENCES students(student_id),
    course_id     INT         NOT NULL REFERENCES courses(course_id),
    semester_id   INT         NOT NULL REFERENCES semesters(semester_id),
    enrolled_date DATE,
    status        VARCHAR(50) NOT NULL,
    midterm_score FLOAT,
    final_score   FLOAT,
    score         FLOAT,
    grade_letter  VARCHAR(5)
);
GO

CREATE TABLE payments (
    payment_id     INT IDENTITY(1,1) PRIMARY KEY,
    student_id     INT           NOT NULL REFERENCES students(student_id),
    semester_id    INT           NOT NULL REFERENCES semesters(semester_id),
    amount         FLOAT         NOT NULL,
    status         VARCHAR(50)   NOT NULL,
    payment_date   DATE,
    payment_method NVARCHAR(100),
    description    NVARCHAR(MAX),
    created_at     DATETIME DEFAULT GETDATE()
);
GO

-- ============================================================
--  2. CHÈN DỮ LIỆU
-- ============================================================
INSERT INTO users (username, password, role, created_at, is_active) VALUES

('admin01','$2b$10$hashAdmin001','admin','2026-01-01 08:00:00',1),
('admin02','$2b$10$hashAdmin002','admin','2026-01-01 08:30:00',1),

('teacher_minh','$2b$10$hashTeach001','teacher','2026-01-05 09:00:00',1),
('teacher_lan','$2b$10$hashTeach002','teacher','2026-01-05 09:30:00',1),
('teacher_hung','$2b$10$hashTeach003','teacher','2026-01-06 10:00:00',1),
('teacher_hoa','$2b$10$hashTeach004','teacher','2026-01-06 10:30:00',1),
('teacher_tam','$2b$10$hashTeach005','teacher','2026-01-07 08:00:00',1),
('teacher_ngoc','$2b$10$hashTeach006','teacher','2026-01-07 08:30:00',1),
('teacher_phuc','$2b$10$hashTeach007','teacher','2026-01-07 09:00:00',1),
('teacher_bao','$2b$10$hashTeach008','teacher','2026-01-07 09:30:00',1),
('teacher_huong','$2b$10$hashTeach009','teacher','2026-01-08 08:00:00',1),
('teacher_long','$2b$10$hashTeach010','teacher','2026-01-08 08:30:00',1),
('teacher_ha','$2b$10$hashTeach011','teacher','2026-01-08 09:00:00',1),
('teacher_khanh','$2b$10$hashTeach012','teacher','2026-01-08 09:30:00',1),
('teacher_anh','$2b$10$hashTeach013','teacher','2026-01-09 08:00:00',1),
('teacher_son','$2b$10$hashTeach014','teacher','2026-01-09 08:30:00',1),
('teacher_tuan','$2b$10$hashTeach015','teacher','2026-01-09 09:00:00',1),
('teacher_mai','$2b$10$hashTeach016','teacher','2026-01-09 09:30:00',1),
('teacher_viet','$2b$10$hashTeach017','teacher','2026-01-10 08:00:00',1),
('teacher_trang','$2b$10$hashTeach018','teacher','2026-01-10 08:30:00',1),
('teacher_nam','$2b$10$hashTeach019','teacher','2026-01-10 09:00:00',1),
('teacher_kiet','$2b$10$hashTeach020','teacher','2026-01-10 09:30:00',1),

('student_nam','$2b$10$hashStud001','student','2026-02-01 07:00:00',1),
('student_linh','$2b$10$hashStud002','student','2026-02-01 07:30:00',1),
('student_tuan','$2b$10$hashStud003','student','2026-02-01 08:00:00',1),
('student_mai','$2b$10$hashStud004','student','2026-02-01 08:30:00',1),
('student_duc','$2b$10$hashStud005','student','2026-02-02 07:00:00',1),

('student_an','$2b$10$hashStud006','student','2026-02-02 07:30:00',1),
('student_ha','$2b$10$hashStud007','student','2026-02-02 08:00:00',1),
('student_trang','$2b$10$hashStud008','student','2026-02-02 08:30:00',1),
('student_quan','$2b$10$hashStud009','student','2026-02-03 07:00:00',1),
('student_phuong','$2b$10$hashStud010','student','2026-02-03 07:30:00',1),

('student_huy','$2b$10$hashStud011','student','2026-02-03 08:00:00',1),
('student_ngan','$2b$10$hashStud012','student','2026-02-03 08:30:00',1),
('student_khoi','$2b$10$hashStud013','student','2026-02-04 07:00:00',1),
('student_yen','$2b$10$hashStud014','student','2026-02-04 07:30:00',1),
('student_dat','$2b$10$hashStud015','student','2026-02-04 08:00:00',1),

('student_thao','$2b$10$hashStud016','student','2026-02-04 08:30:00',1),
('student_my','$2b$10$hashStud017','student','2026-02-05 07:00:00',1),
('student_tri','$2b$10$hashStud018','student','2026-02-05 07:30:00',1),
('student_hien','$2b$10$hashStud019','student','2026-02-05 08:00:00',1),
('student_long','$2b$10$hashStud020','student','2026-02-05 08:30:00',1),

('student_chau','$2b$10$hashStud021','student','2026-02-06 07:00:00',1),
('student_phong','$2b$10$hashStud022','student','2026-02-06 07:30:00',1),
('student_han','$2b$10$hashStud023','student','2026-02-06 08:00:00',1),
('student_gia','$2b$10$hashStud024','student','2026-02-06 08:30:00',1),
('student_vy','$2b$10$hashStud025','student','2026-02-07 07:00:00',1),

('student_bao','$2b$10$hashStud026','student','2026-02-07 07:30:00',1),
('student_thu','$2b$10$hashStud027','student','2026-02-07 08:00:00',1),
('student_khanh','$2b$10$hashStud028','student','2026-02-07 08:30:00',1),
('student_lam','$2b$10$hashStud029','student','2026-02-08 07:00:00',1),
('student_nhi','$2b$10$hashStud030','student','2026-02-08 07:30:00',1),

('student_tam','$2b$10$hashStud031','student','2026-02-08 08:00:00',1),
('student_van','$2b$10$hashStud032','student','2026-02-08 08:30:00',1),
('student_tien','$2b$10$hashStud033','student','2026-02-09 07:00:00',1),
('student_duy','$2b$10$hashStud034','student','2026-02-09 07:30:00',1),
('student_hoa','$2b$10$hashStud035','student','2026-02-09 08:00:00',1),

('student_son','$2b$10$hashStud036','student','2026-02-09 08:30:00',1),
('student_ly','$2b$10$hashStud037','student','2026-02-10 07:00:00',1),
('student_tu','$2b$10$hashStud038','student','2026-02-10 07:30:00',1),
('student_nga','$2b$10$hashStud039','student','2026-02-10 08:00:00',1),
('student_kiet','$2b$10$hashStud040','student','2026-02-10 08:30:00',1),

('student_binh','$2b$10$hashStud041','student','2026-02-11 07:00:00',1),
('student_loc','$2b$10$hashStud042','student','2026-02-11 07:30:00',1),
('student_nhung','$2b$10$hashStud043','student','2026-02-11 08:00:00',1),
('student_oanh','$2b$10$hashStud044','student','2026-02-11 08:30:00',1),
('student_uyen','$2b$10$hashStud045','student','2026-02-12 07:00:00',1),

('student_vinh','$2b$10$hashStud046','student','2026-02-12 07:30:00',1),
('student_dung','$2b$10$hashStud047','student','2026-02-12 08:00:00',1),
('student_luan','$2b$10$hashStud048','student','2026-02-12 08:30:00',1),
('student_hiep','$2b$10$hashStud049','student','2026-02-13 07:00:00',1),
('student_nga2','$2b$10$hashStud050','student','2026-02-13 07:30:00',1);
GO

INSERT INTO departments (department_name, description, created_at) VALUES
(N'Công nghệ thông tin', N'Khoa đào tạo các ngành CNTT, lập trình, mạng máy tính', '2026-01-01 08:00:00'),
(N'Kinh tế',             N'Khoa đào tạo kinh tế, quản trị kinh doanh, kế toán',     '2026-01-01 08:00:00'),
(N'Ngoại ngữ',           N'Khoa đào tạo tiếng Anh, tiếng Nhật, tiếng Trung',        '2026-01-01 08:00:00'),
(N'Cơ khí',              N'Khoa đào tạo cơ khí, tự động hóa, điện tử',              '2026-01-01 08:00:00');
GO

INSERT INTO semesters (name, start_date, end_date, status, created_at) VALUES
(N'Học kỳ 1 - 2025', '2025-02-05', '2025-06-15', 'finished', '2025-01-15 08:00:00'),
(N'Học kỳ 2 - 2025', '2025-08-05', '2025-12-20', 'finished', '2025-07-01 08:00:00'),
(N'Học kỳ 1 - 2026', '2026-02-10', '2026-06-20', 'active',   '2026-01-10 08:00:00'),
(N'Học kỳ 2 - 2026', '2026-08-04', '2026-12-19', 'upcoming', '2026-06-01 08:00:00');
GO

INSERT INTO teachers (name, email, phone, user_id, department_id, created_at) VALUES
(N'Nguyễn Văn Minh', 'minh.nguyen@school.edu.vn', '0901111111', 3, 1, '2026-01-05 09:00:00'),
(N'Trần Thị Lan',    'lan.tran@school.edu.vn',    '0902222222', 4, 1, '2026-01-05 09:30:00'),
(N'Lê Minh Hùng',    'hung.le@school.edu.vn',     '0903333333', 5, 2, '2026-01-06 10:00:00'),
(N'Phạm Thị Hoa',    'hoa.pham@school.edu.vn',    '0904444444', 6, 3, '2026-01-06 10:30:00'),
(N'Đỗ Văn Tâm',      'tam.do@school.edu.vn',      '0905555555', 7, 2, '2026-01-07 08:00:00'),
(N'Nguyễn Thị Ngọc', 'ngoc.nguyen@school.edu.vn', '0906666666', 8, 3, '2026-01-07 08:30:00'),
(N'Vũ Hoàng Phúc',   'phuc.vu@school.edu.vn',     '0907777777', 9, 1, '2026-01-07 09:00:00'),
(N'Hoàng Quốc Bảo',  'bao.hoang@school.edu.vn',   '0908888888', 10, 4, '2026-01-07 09:30:00'),
(N'Bùi Thanh Hương', 'huong.bui@school.edu.vn',   '0909999999', 11, 2, '2026-01-08 08:00:00'),
(N'Trịnh Đức Long',  'long.trinh@school.edu.vn',  '0910000000', 12, 1, '2026-01-08 08:30:00'),
(N'Đặng Thu Hà',     'ha.dang@school.edu.vn',     '0911111112', 13, 3, '2026-01-08 09:00:00'),
(N'Ngô Văn Khánh',   'khanh.ngo@school.edu.vn',   '0912222223', 14, 4, '2026-01-08 09:30:00'),
(N'Phạm Ngọc Anh',   'anh.pham@school.edu.vn',    '0913333334', 15, 1, '2026-01-09 08:00:00'),
(N'Lê Thanh Sơn',    'son.le@school.edu.vn',      '0914444445', 16, 2, '2026-01-09 08:30:00'),
(N'Trương Minh Tuấn','tuan.truong@school.edu.vn', '0915555556', 17, 1, '2026-01-09 09:00:00'),
(N'Võ Thị Mai',      'mai.vo@school.edu.vn',      '0916666667', 18, 3, '2026-01-09 09:30:00'),
(N'Phan Quốc Việt',  'viet.phan@school.edu.vn',   '0917777778', 19, 2, '2026-01-10 08:00:00'),
(N'Đào Thu Trang',   'trang.dao@school.edu.vn',   '0918888889', 20, 4, '2026-01-10 08:30:00'),
(N'Dương Hoàng Nam', 'nam.duong@school.edu.vn',   '0919999990', 21, 1, '2026-01-10 09:00:00'),
(N'Mai Tuấn Kiệt',   'kiet.mai@school.edu.vn',    '0920000001', 22, 2, '2026-01-10 09:30:00');
GO

INSERT INTO students (name, email, phone, date_of_birth, enrollment_year, gpa, user_id, department_id, created_at) VALUES
(N'Lê Văn Nam',       'nam.le@student.edu.vn',       '0911111111', '2005-05-12', 2025, 3.20, 23, 1, '2026-02-01'),
(N'Nguyễn Thị Linh',  'linh.nguyen@student.edu.vn',  '0912222222', '2005-08-25', 2025, 3.65, 24, 1, '2026-02-01'),
(N'Đỗ Minh Tuấn',     'tuan.do@student.edu.vn',      '0913333333', '2004-11-03', 2025, 2.90, 25, 2, '2026-02-02'),
(N'Vũ Thị Mai',       'mai.vu@student.edu.vn',       '0914444444', '2005-03-17', 2026, 3.80, 26, 1, '2026-02-02'),
(N'Hoàng Văn Đức',    'duc.hoang@student.edu.vn',    '0915555555', '2004-07-30', 2025, 3.10, 27, 2, '2026-02-03'),
(N'Phạm Gia An',      'an.pham@student.edu.vn',      '0916666666', '2005-02-10', 2026, 3.45, 28, 1, '2026-02-03'),
(N'Trần Thu Hà',      'ha.tran@student.edu.vn',      '0917777777', '2005-06-22', 2025, 3.60, 29, 3, '2026-02-04'),
(N'Ngô Minh Khôi',     'khoi.ngo@student.edu.vn',    '0918888888', '2004-12-01', 2025, 2.85, 30, 2, '2026-02-04'),
(N'Bùi Thu Trang',    'trang.bui@student.edu.vn',    '0919999999', '2005-04-15', 2026, 3.75, 31, 1, '2026-02-04'),
(N'Lê Tuấn Anh',      'anh.le@student.edu.vn',       '0920000000', '2005-08-18', 2026, 3.40, 32, 1, '2026-02-04'),

-- student_id 11-20
(N'Trần Hải Yến',     'yen.tran@student.edu.vn',     '0921111111', '2004-09-20', 2025, 3.15, 33, 3, '2026-02-05'),
(N'Nguyễn Quốc Huy',  'huy.nguyen@student.edu.vn',   '0922222222', '2005-01-05', 2026, 3.55, 34, 1, '2026-02-05'),
(N'Phạm Mai Phương',  'phuong.pham@student.edu.vn',  '0923333333', '2005-07-12', 2026, 3.90, 35, 1, '2026-02-05'),
(N'Đỗ Thanh Tùng',    'tung.do@student.edu.vn',      '0924444444', '2004-11-27', 2025, 2.95, 36, 2, '2026-02-05'),
(N'Vũ Khánh Linh',    'linh.vu@student.edu.vn',      '0925555555', '2005-03-09', 2026, 3.70, 37, 1, '2026-02-06'),
(N'Ngô Bảo Ngọc',     'ngoc.ngo@student.edu.vn',     '0926666666', '2005-06-14', 2026, 3.85, 38, 3, '2026-02-06'),
(N'Lê Minh Thư',      'thu.le@student.edu.vn',       '0927777777', '2005-10-11', 2026, 3.50, 39, 1, '2026-02-06'),
(N'Trần Hoàng Việt',  'viet.tran@student.edu.vn',    '0928888888', '2004-08-03', 2025, 3.05, 40, 2, '2026-02-06'),
(N'Phạm Diệu Linh',   'linh.pham@student.edu.vn',    '0929999999', '2005-05-28', 2026, 3.95, 41, 1, '2026-02-07'),
(N'Đỗ Đức Thắng',     'thang.do@student.edu.vn',     '0930000000', '2004-10-19', 2025, 2.75, 42, 4, '2026-02-07'),

-- student_id 21-30
(N'Nguyễn Hà My',     'my.nguyen@student.edu.vn',    '0931111111', '2005-01-18', 2026, 3.60, 43, 1, '2026-02-07'),
(N'Vũ Quốc Đạt',      'dat.vu@student.edu.vn',       '0932222222', '2004-09-09', 2025, 3.10, 44, 2, '2026-02-07'),
(N'Bùi Ngọc Hân',     'han.bui@student.edu.vn',      '0933333333', '2005-04-21', 2026, 3.85, 45, 3, '2026-02-08'),
(N'Phạm Trọng Nhân',  'nhan.pham@student.edu.vn',    '0934444444', '2005-06-30', 2026, 3.45, 46, 1, '2026-02-08'),
(N'Lê Phương Thảo',   'thao.le@student.edu.vn',      '0935555555', '2005-02-14', 2026, 3.90, 47, 1, '2026-02-08'),
(N'Trần Minh Trí',    'tri.tran@student.edu.vn',     '0936666666', '2004-11-11', 2025, 3.00, 48, 2, '2026-02-08'),
(N'Nguyễn Tự An',     'an.nguyen@student.edu.vn',    '0937777777', '2005-03-03', 2026, 3.55, 49, 1, '2026-02-09'),
(N'Đỗ Kim Chi',       'chi.do@student.edu.vn',       '0938888888', '2005-08-08', 2026, 3.75, 50, 3, '2026-02-09'),
(N'Vũ Hồng Nhung',    'nhung.vu@student.edu.vn',     '0939999999', '2005-07-17', 2026, 3.65, 51, 1, '2026-02-09'),
(N'Lê Quang Huy',     'huy.le@student.edu.vn',       '0940000000', '2004-12-24', 2025, 3.20, 52, 2, '2026-02-09'),

-- student_id 31-40
(N'Phạm Bảo Châu',    'chau.pham@student.edu.vn',    '0941111111', '2005-01-28', 2026, 3.95, 53, 1, '2026-02-10'),
(N'Ngô Tuấn Phong',   'phong.ngo@student.edu.vn',    '0942222222', '2004-10-16', 2025, 2.88, 54, 4, '2026-02-10'),
(N'Bùi Hoàng Yến',    'yen.bui@student.edu.vn',      '0943333333', '2005-05-07', 2026, 3.70, 55, 3, '2026-02-10'),
(N'Trần Gia Huy',     'huy.tran@student.edu.vn',     '0944444444', '2005-09-01', 2026, 3.50, 56, 1, '2026-02-10'),
(N'Đỗ Thu Hiền',      'hien.do@student.edu.vn',      '0945555555', '2005-04-13', 2026, 3.80, 57, 1, '2026-02-11'),
(N'Nguyễn Bảo Long',  'long.nguyen@student.edu.vn',  '0946666666', '2004-07-07', 2025, 3.05, 58, 2, '2026-02-11'),
(N'Phạm Ngọc Trâm',   'tram.pham@student.edu.vn',    '0947777777', '2005-06-25', 2026, 3.92, 59, 3, '2026-02-11'),
(N'Lê Hữu Đạt',       'dat.le@student.edu.vn',       '0948888888', '2005-03-19', 2026, 3.35, 60, 1, '2026-02-11'),
(N'Vũ Thanh Hà',      'ha.vu@student.edu.vn',        '0949999999', '2005-02-09', 2026, 3.60, 61, 1, '2026-02-12'),
(N'Trần Minh Đức',    'duc.tran@student.edu.vn',     '0950000000', '2004-11-29', 2025, 2.95, 62, 2, '2026-02-12'),

-- student_id 41-50
(N'Phan Gia Bảo',     'bao.phan@student.edu.vn',     '0951111111', '2005-01-12', 2026, 3.68, 63, 1, '2026-02-12'),
(N'Đoàn Thu Hà',      'ha.doan@student.edu.vn',      '0952222222', '2005-08-14', 2026, 3.82, 64, 3, '2026-02-12'),
(N'Ngô Nhật Quang',   'quang.ngo@student.edu.vn',    '0953333333', '2004-09-06', 2025, 3.12, 65, 2, '2026-02-13'),
(N'Bùi Thảo Vy',      'vy.bui@student.edu.vn',       '0954444444', '2005-04-02', 2026, 3.88, 66, 1, '2026-02-13'),
(N'Lê Công Thành',    'thanh.le@student.edu.vn',     '0955555555', '2004-12-21', 2025, 2.98, 67, 4, '2026-02-13'),
(N'Trần Ngọc Mai',    'mai.tran@student.edu.vn',     '0956666666', '2005-07-05', 2026, 3.76, 68, 1, '2026-02-13'),
(N'Nguyễn Đức Vinh',  'vinh.nguyen@student.edu.vn',  '0957777777', '2005-03-15', 2026, 3.42, 69, 2, '2026-02-14'),
(N'Phạm Tuệ Nhi',     'nhi.pham@student.edu.vn',     '0958888888', '2005-10-10', 2026, 3.91, 70, 3, '2026-02-14'),
(N'Võ Khánh Duy',     'duy.vo@student.edu.vn',       '0959999999', '2004-08-26', 2025, 3.08, 71, 1, '2026-02-14'),
(N'Đặng Gia Linh',    'linh.dang@student.edu.vn',    '0960000000', '2005-05-23', 2026, 3.87, 72, 1, '2026-02-14');
GO

INSERT INTO courses 
(course_name, description, credits, teacher_id, department_id, semester_id, created_at)
VALUES
(N'Lập trình Python cơ bản',        N'Nhập môn lập trình với Python',             3,1,1,1,'2026-02-01 08:00:00'),
(N'Cơ sở dữ liệu',                  N'Thiết kế và quản trị cơ sở dữ liệu SQL',    3,2,1,1,'2026-02-01 08:00:00'),
(N'Kinh tế vi mô',                  N'Các nguyên lý kinh tế vi mô cơ bản',        2,3,2,1,'2026-02-01 08:00:00'),
(N'Tiếng Anh giao tiếp',            N'Kỹ năng nghe nói tiếng Anh thực tế',        2,4,3,2,'2026-08-01 08:00:00'),
(N'Lập trình Web',                  N'HTML CSS JavaScript',                       3,1,1,2,'2026-08-01 08:00:00'),
(N'Quản trị kinh doanh',            N'Các kỹ năng quản trị doanh nghiệp',         3,3,2,2,'2026-08-01 08:00:00'),

(N'Cấu trúc dữ liệu và Giải thuật', N'Phân tích và thiết kế giải thuật',          3,2,1,3,'2027-02-01 08:00:00'),
(N'Lập trình hướng đối tượng',      N'OOP với Java',                              3,1,1,3,'2027-02-01 08:00:00'),
(N'Mạng máy tính',                  N'Networking Fundamentals',                   3,5,1,3,'2027-02-01 08:00:00'),
(N'Hệ điều hành',                   N'Linux Windows Server',                      3,6,1,3,'2027-02-01 08:00:00'),
(N'Nguyên lý kế toán',              N'Accounting Principles',                     3,7,2,3,'2027-02-01 08:00:00'),
(N'Marketing căn bản',              N'Basic Marketing',                           3,8,2,3,'2027-02-01 08:00:00'),
(N'Tiếng Trung thương mại',         N'Business Chinese',                          2,9,3,3,'2027-02-01 08:00:00'),
(N'Tiếng Nhật N3',                  N'Japanese Intermediate',                     2,10,3,3,'2027-02-01 08:00:00'),
(N'Điện tử cơ bản',                 N'Electronic Basics',                         3,11,4,3,'2027-02-01 08:00:00'),
(N'Tự động hóa',                    N'PLC Automation',                            3,12,4,3,'2027-02-01 08:00:00'),

(N'AI căn bản',                     N'Introduction to AI',                        3,13,1,4,'2027-08-01 08:00:00'),
(N'Phân tích dữ liệu',              N'Data Analytics',                            3,14,1,4,'2027-08-01 08:00:00'),
(N'Tài chính doanh nghiệp',         N'Corporate Finance',                         3,15,2,4,'2027-08-01 08:00:00'),
(N'Quản trị nhân lực',              N'Human Resource Management',                 3,16,2,4,'2027-08-01 08:00:00'),
(N'Tiếng Hàn giao tiếp',            N'Basic Korean',                              2,17,3,4,'2027-08-01 08:00:00'),
(N'Biên phiên dịch',                N'Translation Skills',                        2,18,3,4,'2027-08-01 08:00:00'),
(N'Cơ điện tử',                     N'Mechatronics',                              3,19,4,4,'2027-08-01 08:00:00'),
(N'Robot công nghiệp',              N'Industrial Robotics',                       3,20,4,4,'2027-08-01 08:00:00');
GO

-- ============================================================
--  DỮ LIỆU CHO BẢNG ENROLLMENTS
-- ============================================================
INSERT INTO enrollments (student_id, course_id, semester_id, enrolled_date, status, score, grade_letter) VALUES
-- Học kỳ 1 - 2025 (Semester 1) - Dành cho học sinh nhập học năm 2025 (student_id: 1,2,3,5,7,8,9,10,12,14,15,17,18,20,21,23,25,27,28,30,32,33,35,36,38,40,42,44,45,47,49,50)
(1, 1, 1, '2025-02-06', 'completed', 8.5, 'B+'),
(1, 2, 1, '2025-02-06', 'completed', 7.5, 'B'),
(2, 1, 1, '2025-02-06', 'completed', 9.0, 'A'),
(2, 3, 1, '2025-02-07', 'completed', 8.0, 'B+'),
(3, 2, 1, '2025-02-06', 'completed', 6.5, 'C+'),
(3, 3, 1, '2025-02-07', 'completed', 7.0, 'B'),
(5, 1, 1, '2025-02-06', 'completed', 8.2, 'B+'),
(5, 2, 1, '2025-02-06', 'completed', 7.8, 'B+'),
(7, 1, 1, '2025-02-06', 'completed', 6.0, 'C'),
(7, 3, 1, '2025-02-07', 'completed', 5.5, 'D+'),
(8, 2, 1, '2025-02-06', 'completed', 7.2, 'B'),
(9, 1, 1, '2025-02-06', 'completed', 8.8, 'A'),
(10, 2, 1, '2025-02-06', 'completed', 7.0, 'B'),
(10, 3, 1, '2025-02-07', 'completed', 6.5, 'C+'),
(12, 1, 1, '2025-02-06', 'completed', 9.2, 'A'),
(14, 2, 1, '2025-02-06', 'completed', 8.0, 'B+'),
(15, 1, 1, '2025-02-06', 'completed', 7.5, 'B'),
(15, 3, 1, '2025-02-07', 'completed', 7.8, 'B+'),
(17, 2, 1, '2025-02-06', 'completed', 6.8, 'C+'),
(18, 1, 1, '2025-02-06', 'completed', 8.5, 'B+'),
(20, 3, 1, '2025-02-07', 'completed', 7.2, 'B'),
(21, 1, 1, '2025-02-06', 'completed', 9.5, 'A+'),
(23, 2, 1, '2025-02-06', 'completed', 8.3, 'B+'),
(25, 1, 1, '2025-02-06', 'completed', 7.0, 'B'),
(27, 3, 1, '2025-02-07', 'completed', 6.0, 'C'),
(28, 2, 1, '2025-02-06', 'completed', 7.5, 'B'),
(30, 1, 1, '2025-02-06', 'completed', 8.7, 'A'),
(32, 2, 1, '2025-02-06', 'completed', 8.0, 'B+'),
(33, 3, 1, '2025-02-07', 'completed', 6.5, 'C+'),
(35, 1, 1, '2025-02-06', 'completed', 9.0, 'A'),
(36, 2, 1, '2025-02-06', 'completed', 7.8, 'B+'),
(38, 1, 1, '2025-02-06', 'completed', 8.2, 'B+'),
(40, 3, 1, '2025-02-07', 'completed', 5.8, 'D+'),
(42, 2, 1, '2025-02-06', 'completed', 6.5, 'C+'),
(44, 1, 1, '2025-02-06', 'completed', 8.0, 'B+'),
(45, 3, 1, '2025-02-07', 'completed', 7.0, 'B'),
(47, 1, 1, '2025-02-06', 'completed', 9.3, 'A'),
(49, 2, 1, '2025-02-06', 'completed', 7.5, 'B'),
(50, 1, 1, '2025-02-06', 'completed', 8.5, 'B+'),
(50, 3, 1, '2025-02-07', 'completed', 7.2, 'B'),

-- Học kỳ 2 - 2025 (Semester 2) - Dành cho học sinh nhập học năm 2025
(1, 4, 2, '2025-08-06', 'completed', 8.0, 'B+'),
(1, 5, 2, '2025-08-06', 'completed', 8.5, 'B+'),
(2, 4, 2, '2025-08-06', 'completed', 9.0, 'A'),
(2, 6, 2, '2025-08-07', 'completed', 8.5, 'B+'),
(3, 5, 2, '2025-08-06', 'completed', 7.0, 'B'),
(3, 6, 2, '2025-08-07', 'completed', 6.5, 'C+'),
(5, 4, 2, '2025-08-06', 'completed', 8.2, 'B+'),
(5, 5, 2, '2025-08-06', 'completed', 7.5, 'B'),
(7, 6, 2, '2025-08-07', 'completed', 5.5, 'D+'),
(8, 4, 2, '2025-08-06', 'completed', 8.0, 'B+'),
(9, 5, 2, '2025-08-06', 'completed', 8.8, 'A'),
(10, 6, 2, '2025-08-07', 'completed', 7.2, 'B'),
(12, 4, 2, '2025-08-06', 'completed', 9.2, 'A'),
(14, 5, 2, '2025-08-06', 'completed', 7.8, 'B+'),
(15, 6, 2, '2025-08-07', 'completed', 7.0, 'B'),
(17, 4, 2, '2025-08-06', 'completed', 6.5, 'C+'),
(18, 5, 2, '2025-08-06', 'completed', 8.3, 'B+'),
(20, 6, 2, '2025-08-07', 'completed', 7.5, 'B'),
(21, 4, 2, '2025-08-06', 'completed', 9.5, 'A+'),
(23, 5, 2, '2025-08-06', 'completed', 8.0, 'B+'),
(25, 6, 2, '2025-08-07', 'completed', 6.0, 'C'),
(27, 4, 2, '2025-08-06', 'completed', 7.0, 'B'),
(28, 5, 2, '2025-08-06', 'completed', 7.8, 'B+'),
(30, 6, 2, '2025-08-07', 'completed', 8.0, 'B+'),
(32, 4, 2, '2025-08-06', 'completed', 8.5, 'B+'),
(33, 5, 2, '2025-08-06', 'completed', 6.8, 'C+'),
(35, 6, 2, '2025-08-07', 'completed', 8.2, 'B+'),
(36, 4, 2, '2025-08-06', 'completed', 7.5, 'B'),
(38, 5, 2, '2025-08-06', 'completed', 8.7, 'A'),
(40, 6, 2, '2025-08-07', 'completed', 5.0, 'D'),
(42, 4, 2, '2025-08-06', 'completed', 6.5, 'C+'),
(44, 5, 2, '2025-08-06', 'completed', 8.0, 'B+'),
(45, 6, 2, '2025-08-07', 'completed', 7.0, 'B'),
(47, 4, 2, '2025-08-06', 'completed', 9.0, 'A'),
(49, 5, 2, '2025-08-06', 'completed', 7.5, 'B'),
(50, 6, 2, '2025-08-07', 'completed', 7.8, 'B+'),

-- Học kỳ 1 - 2026 (Semester 3) - Tất cả học sinh đều học
(1, 7, 3, '2026-02-10', 'completed', 8.5, 'B+'),
(1, 8, 3, '2026-02-10', 'completed', 8.0, 'B+'),
(2, 7, 3, '2026-02-10', 'completed', 9.0, 'A'),
(2, 9, 3, '2026-02-11', 'completed', 8.5, 'B+'),
(3, 8, 3, '2026-02-10', 'completed', 7.0, 'B'),
(3, 10, 3, '2026-02-11', 'completed', 6.5, 'C+'),
(4, 7, 3, '2026-02-10', 'completed', 9.5, 'A+'),
(4, 8, 3, '2026-02-10', 'completed', 9.0, 'A'),
(5, 9, 3, '2026-02-11', 'completed', 7.5, 'B'),
(5, 11, 3, '2026-02-11', 'completed', 7.0, 'B'),
(6, 7, 3, '2026-02-10', 'completed', 8.2, 'B+'),
(6, 12, 3, '2026-02-11', 'completed', 7.8, 'B+'),
(7, 8, 3, '2026-02-10', 'completed', 6.0, 'C'),
(7, 13, 3, '2026-02-11', 'completed', 5.5, 'D+'),
(8, 7, 3, '2026-02-10', 'completed', 8.8, 'A'),
(8, 14, 3, '2026-02-11', 'completed', 7.5, 'B'),
(9, 9, 3, '2026-02-11', 'completed', 7.2, 'B'),
(9, 15, 3, '2026-02-11', 'completed', 6.8, 'C+'),
(10, 7, 3, '2026-02-10', 'completed', 8.0, 'B+'),
(10, 16, 3, '2026-02-11', 'completed', 7.0, 'B'),
(11, 8, 3, '2026-02-10', 'completed', 8.5, 'B+'),
(11, 7, 3, '2026-02-10', 'completed', 8.3, 'B+'),
(12, 9, 3, '2026-02-11', 'completed', 9.2, 'A'),
(12, 10, 3, '2026-02-11', 'completed', 8.8, 'A'),
(13, 7, 3, '2026-02-10', 'completed', 7.5, 'B'),
(13, 11, 3, '2026-02-11', 'completed', 7.0, 'B'),
(14, 8, 3, '2026-02-10', 'completed', 8.0, 'B+'),
(14, 12, 3, '2026-02-11', 'completed', 7.5, 'B'),
(15, 7, 3, '2026-02-10', 'completed', 8.7, 'A'),
(15, 13, 3, '2026-02-11', 'completed', 7.8, 'B+'),
(16, 9, 3, '2026-02-11', 'completed', 7.3, 'B'),
(16, 14, 3, '2026-02-11', 'completed', 6.5, 'C+'),
(17, 7, 3, '2026-02-10', 'completed', 6.8, 'C+'),
(17, 15, 3, '2026-02-11', 'completed', 6.0, 'C'),
(18, 8, 3, '2026-02-10', 'completed', 8.2, 'B+'),
(18, 16, 3, '2026-02-11', 'completed', 7.2, 'B'),
(19, 7, 3, '2026-02-10', 'completed', 9.0, 'A'),
(19, 9, 3, '2026-02-11', 'completed', 8.5, 'B+'),
(20, 8, 3, '2026-02-10', 'completed', 7.0, 'B'),
(20, 10, 3, '2026-02-11', 'completed', 6.5, 'C+'),
(21, 7, 3, '2026-02-10', 'completed', 9.3, 'A'),
(21, 11, 3, '2026-02-11', 'completed', 8.8, 'A'),
(22, 8, 3, '2026-02-10', 'completed', 8.0, 'B+'),
(22, 12, 3, '2026-02-11', 'completed', 7.5, 'B'),
(23, 7, 3, '2026-02-10', 'completed', 7.8, 'B+'),
(23, 13, 3, '2026-02-11', 'completed', 7.0, 'B'),
(24, 9, 3, '2026-02-11', 'completed', 8.5, 'B+'),
(24, 14, 3, '2026-02-11', 'completed', 7.8, 'B+'),
(25, 7, 3, '2026-02-10', 'completed', 6.5, 'C+'),
(25, 15, 3, '2026-02-11', 'completed', 6.0, 'C'),
(26, 8, 3, '2026-02-10', 'completed', 8.3, 'B+'),
(26, 16, 3, '2026-02-11', 'completed', 7.2, 'B'),
(27, 7, 3, '2026-02-10', 'completed', 7.5, 'B'),
(27, 9, 3, '2026-02-11', 'completed', 7.0, 'B'),
(28, 8, 3, '2026-02-10', 'completed', 8.7, 'A'),
(28, 10, 3, '2026-02-11', 'completed', 7.5, 'B'),
(29, 7, 3, '2026-02-10', 'completed', 9.2, 'A'),
(29, 11, 3, '2026-02-11', 'completed', 8.5, 'B+'),
(30, 8, 3, '2026-02-10', 'completed', 7.2, 'B'),
(30, 12, 3, '2026-02-11', 'completed', 6.8, 'C+'),
(31, 7, 3, '2026-02-10', 'completed', 8.0, 'B+'),
(31, 13, 3, '2026-02-11', 'completed', 7.5, 'B'),
(32, 9, 3, '2026-02-11', 'completed', 8.2, 'B+'),
(32, 14, 3, '2026-02-11', 'completed', 7.0, 'B'),
(33, 7, 3, '2026-02-10', 'completed', 6.8, 'C+'),
(33, 15, 3, '2026-02-11', 'completed', 6.0, 'C'),
(34, 8, 3, '2026-02-10', 'completed', 8.5, 'B+'),
(34, 16, 3, '2026-02-11', 'completed', 7.8, 'B+'),
(35, 7, 3, '2026-02-10', 'completed', 9.0, 'A'),
(35, 9, 3, '2026-02-11', 'completed', 8.5, 'B+'),
(36, 8, 3, '2026-02-10', 'completed', 7.5, 'B'),
(36, 10, 3, '2026-02-11', 'completed', 7.0, 'B'),
(37, 7, 3, '2026-02-10', 'completed', 8.8, 'A'),
(37, 11, 3, '2026-02-11', 'completed', 8.0, 'B+'),
(38, 8, 3, '2026-02-10', 'completed', 7.0, 'B'),
(38, 12, 3, '2026-02-11', 'completed', 6.5, 'C+'),
(39, 7, 3, '2026-02-10', 'completed', 9.1, 'A'),
(39, 13, 3, '2026-02-11', 'completed', 8.2, 'B+'),
(40, 9, 3, '2026-02-11', 'completed', 6.5, 'C+'),
(40, 14, 3, '2026-02-11', 'completed', 5.8, 'D+'),
(41, 7, 3, '2026-02-10', 'completed', 8.4, 'B+'),
(41, 15, 3, '2026-02-11', 'completed', 7.5, 'B'),
(42, 8, 3, '2026-02-10', 'completed', 7.2, 'B'),
(42, 16, 3, '2026-02-11', 'completed', 6.8, 'C+'),
(43, 7, 3, '2026-02-10', 'completed', 8.9, 'A'),
(43, 9, 3, '2026-02-11', 'completed', 8.0, 'B+'),
(44, 8, 3, '2026-02-10', 'completed', 7.5, 'B'),
(44, 10, 3, '2026-02-11', 'completed', 7.0, 'B'),
(45, 7, 3, '2026-02-10', 'completed', 8.6, 'A'),
(45, 11, 3, '2026-02-11', 'completed', 7.8, 'B+'),
(46, 8, 3, '2026-02-10', 'completed', 8.0, 'B+'),
(46, 12, 3, '2026-02-11', 'completed', 7.2, 'B'),
(47, 7, 3, '2026-02-10', 'completed', 9.4, 'A+'),
(47, 13, 3, '2026-02-11', 'completed', 8.5, 'B+'),
(48, 9, 3, '2026-02-11', 'completed', 7.0, 'B'),
(48, 14, 3, '2026-02-11', 'completed', 6.5, 'C+'),
(49, 7, 3, '2026-02-10', 'completed', 8.2, 'B+'),
(49, 15, 3, '2026-02-11', 'completed', 7.5, 'B'),
(50, 8, 3, '2026-02-10', 'completed', 8.5, 'B+'),
(50, 16, 3, '2026-02-11', 'completed', 7.8, 'B+'),

-- Học kỳ 2 - 2026 (Semester 4) - Tất cả học sinh đều enrolled
(1, 17, 4, '2026-08-05', 'enrolled', NULL, NULL),
(2, 17, 4, '2026-08-05', 'enrolled', NULL, NULL),
(3, 18, 4, '2026-08-06', 'enrolled', NULL, NULL),
(4, 17, 4, '2026-08-05', 'enrolled', NULL, NULL),
(5, 19, 4, '2026-08-06', 'enrolled', NULL, NULL),
(6, 17, 4, '2026-08-05', 'enrolled', NULL, NULL),
(7, 20, 4, '2026-08-06', 'enrolled', NULL, NULL),
(8, 17, 4, '2026-08-05', 'enrolled', NULL, NULL),
(9, 21, 4, '2026-08-06', 'enrolled', NULL, NULL),
(10, 17, 4, '2026-08-05', 'enrolled', NULL, NULL),
(11, 22, 4, '2026-08-06', 'enrolled', NULL, NULL),
(12, 17, 4, '2026-08-05', 'enrolled', NULL, NULL),
(13, 23, 4, '2026-08-06', 'enrolled', NULL, NULL),
(14, 17, 4, '2026-08-05', 'enrolled', NULL, NULL),
(15, 24, 4, '2026-08-06', 'enrolled', NULL, NULL),
(16, 17, 4, '2026-08-05', 'enrolled', NULL, NULL),
(17, 18, 4, '2026-08-06', 'enrolled', NULL, NULL),
(18, 17, 4, '2026-08-05', 'enrolled', NULL, NULL),
(19, 19, 4, '2026-08-06', 'enrolled', NULL, NULL),
(20, 17, 4, '2026-08-05', 'enrolled', NULL, NULL),
(21, 20, 4, '2026-08-06', 'enrolled', NULL, NULL),
(22, 17, 4, '2026-08-05', 'enrolled', NULL, NULL),
(23, 21, 4, '2026-08-06', 'enrolled', NULL, NULL),
(24, 17, 4, '2026-08-05', 'enrolled', NULL, NULL),
(25, 22, 4, '2026-08-06', 'enrolled', NULL, NULL),
(26, 17, 4, '2026-08-05', 'enrolled', NULL, NULL),
(27, 23, 4, '2026-08-06', 'enrolled', NULL, NULL),
(28, 17, 4, '2026-08-05', 'enrolled', NULL, NULL),
(29, 24, 4, '2026-08-06', 'enrolled', NULL, NULL),
(30, 17, 4, '2026-08-05', 'enrolled', NULL, NULL),
(31, 18, 4, '2026-08-06', 'enrolled', NULL, NULL),
(32, 17, 4, '2026-08-05', 'enrolled', NULL, NULL),
(33, 19, 4, '2026-08-06', 'enrolled', NULL, NULL),
(34, 17, 4, '2026-08-05', 'enrolled', NULL, NULL),
(35, 20, 4, '2026-08-06', 'enrolled', NULL, NULL),
(36, 17, 4, '2026-08-05', 'enrolled', NULL, NULL),
(37, 21, 4, '2026-08-06', 'enrolled', NULL, NULL),
(38, 17, 4, '2026-08-05', 'enrolled', NULL, NULL),
(39, 22, 4, '2026-08-06', 'enrolled', NULL, NULL),
(40, 17, 4, '2026-08-05', 'enrolled', NULL, NULL),
(41, 23, 4, '2026-08-06', 'enrolled', NULL, NULL),
(42, 17, 4, '2026-08-05', 'enrolled', NULL, NULL),
(43, 24, 4, '2026-08-06', 'enrolled', NULL, NULL),
(44, 17, 4, '2026-08-05', 'enrolled', NULL, NULL),
(45, 18, 4, '2026-08-06', 'enrolled', NULL, NULL),
(46, 17, 4, '2026-08-05', 'enrolled', NULL, NULL),
(47, 19, 4, '2026-08-06', 'enrolled', NULL, NULL),
(48, 17, 4, '2026-08-05', 'enrolled', NULL, NULL),
(49, 20, 4, '2026-08-06', 'enrolled', NULL, NULL),
(50, 17, 4, '2026-08-05', 'enrolled', NULL, NULL);
GO

-- ============================================================
--  DỮ LIỆU CHO BẢNG PAYMENTS 
-- ============================================================
INSERT INTO payments (student_id, semester_id, amount, status, payment_date, payment_method, description, created_at) VALUES
-- Học kỳ 1 - 2025 (Semester 1) - Tiếp tục từ dòng 44
(44, 1, 4500000, 'paid', '2025-02-05', N'Chuyển khoản', N'Học phí học kỳ 1/2025', '2025-02-05 14:30:00'),
(45, 1, 3000000, 'paid', '2025-02-06', N'Tiền mặt', N'Học phí học kỳ 1/2025', '2025-02-06 09:00:00'),
(47, 1, 4500000, 'paid', '2025-02-04', N'ATM', N'Học phí học kỳ 1/2025', '2025-02-04 11:00:00'),
(49, 1, 3000000, 'paid', '2025-02-07', N'Chuyển khoản', N'Học phí học kỳ 1/2025', '2025-02-07 10:00:00'),
(50, 1, 4500000, 'pending', NULL, NULL, N'Học phí học kỳ 1/2025', '2025-02-01 12:00:00'),

-- Học kỳ 2 - 2025 (Semester 2)
(1, 2, 4500000, 'paid', '2025-08-04', N'Chuyển khoản', N'Học phí học kỳ 2/2025', '2025-08-04 09:00:00'),
(2, 2, 4500000, 'paid', '2025-08-05', N'Tiền mặt', N'Học phí học kỳ 2/2025', '2025-08-05 10:00:00'),
(3, 2, 3000000, 'paid', '2025-08-05', N'Chuyển khoản', N'Học phí học kỳ 2/2025', '2025-08-05 11:00:00'),
(5, 2, 3000000, 'paid', '2025-08-06', N'ATM', N'Học phí học kỳ 2/2025', '2025-08-06 14:00:00'),
(7, 2, 3000000, 'overdue', NULL, NULL, N'Học phí học kỳ 2/2025', '2025-08-01 08:00:00'),
(8, 2, 4500000, 'paid', '2025-08-05', N'Chuyển khoản', N'Học phí học kỳ 2/2025', '2025-08-05 09:30:00'),
(9, 2, 4500000, 'paid', '2025-08-04', N'Tiền mặt', N'Học phí học kỳ 2/2025', '2025-08-04 14:00:00'),
(10, 2, 3000000, 'paid', '2025-08-06', N'Chuyển khoản', N'Học phí học kỳ 2/2025', '2025-08-06 10:00:00'),
(12, 2, 4500000, 'paid', '2025-08-05', N'ATM', N'Học phí học kỳ 2/2025', '2025-08-05 15:00:00'),
(14, 2, 3000000, 'paid', '2025-08-07', N'Chuyển khoản', N'Học phí học kỳ 2/2025', '2025-08-07 09:00:00'),
(15, 2, 4500000, 'paid', '2025-08-06', N'Tiền mặt', N'Học phí học kỳ 2/2025', '2025-08-06 11:00:00'),
(17, 2, 3000000, 'paid', '2025-08-08', N'Chuyển khoản', N'Học phí học kỳ 2/2025', '2025-08-08 10:00:00'),
(18, 2, 4500000, 'paid', '2025-08-05', N'ATM', N'Học phí học kỳ 2/2025', '2025-08-05 13:00:00'),
(20, 2, 3000000, 'pending', NULL, NULL, N'Học phí học kỳ 2/2025', '2025-08-01 09:00:00'),
(21, 2, 4500000, 'paid', '2025-08-04', N'Chuyển khoản', N'Học phí học kỳ 2/2025', '2025-08-04 08:30:00'),
(23, 2, 4500000, 'paid', '2025-08-06', N'Tiền mặt', N'Học phí học kỳ 2/2025', '2025-08-06 09:00:00'),
(25, 2, 3000000, 'paid', '2025-08-07', N'Chuyển khoản', N'Học phí học kỳ 2/2025', '2025-08-07 14:00:00'),
(27, 2, 3000000, 'overdue', NULL, NULL, N'Học phí học kỳ 2/2025', '2025-08-01 10:00:00'),
(28, 2, 4500000, 'paid', '2025-08-05', N'ATM', N'Học phí học kỳ 2/2025', '2025-08-05 16:00:00'),
(30, 2, 4500000, 'paid', '2025-08-06', N'Chuyển khoản', N'Học phí học kỳ 2/2025', '2025-08-06 08:00:00'),
(32, 2, 3000000, 'paid', '2025-08-08', N'Tiền mặt', N'Học phí học kỳ 2/2025', '2025-08-08 11:00:00'),
(33, 2, 3000000, 'paid', '2025-08-07', N'Chuyển khoản', N'Học phí học kỳ 2/2025', '2025-08-07 13:30:00'),
(35, 2, 4500000, 'paid', '2025-08-04', N'ATM', N'Học phí học kỳ 2/2025', '2025-08-04 15:30:00'),
(36, 2, 3000000, 'paid', '2025-08-06', N'Chuyển khoản', N'Học phí học kỳ 2/2025', '2025-08-06 12:00:00'),
(38, 2, 4500000, 'paid', '2025-08-05', N'Tiền mặt', N'Học phí học kỳ 2/2025', '2025-08-05 10:30:00'),
(40, 2, 3000000, 'pending', NULL, NULL, N'Học phí học kỳ 2/2025', '2025-08-01 11:00:00'),
(42, 2, 3000000, 'paid', '2025-08-07', N'Chuyển khoản', N'Học phí học kỳ 2/2025', '2025-08-07 09:30:00'),
(44, 2, 4500000, 'paid', '2025-08-05', N'Chuyển khoản', N'Học phí học kỳ 2/2025', '2025-08-05 14:30:00'),
(45, 2, 3000000, 'paid', '2025-08-06', N'Tiền mặt', N'Học phí học kỳ 2/2025', '2025-08-06 09:00:00'),
(47, 2, 4500000, 'paid', '2025-08-04', N'ATM', N'Học phí học kỳ 2/2025', '2025-08-04 11:00:00'),
(49, 2, 3000000, 'paid', '2025-08-07', N'Chuyển khoản', N'Học phí học kỳ 2/2025', '2025-08-07 10:00:00'),
(50, 2, 4500000, 'pending', NULL, NULL, N'Học phí học kỳ 2/2025', '2025-08-01 12:00:00'),

-- Học kỳ 1 - 2026 (Semester 3) - Tất cả 50 học sinh
(1, 3, 4500000, 'paid', '2026-02-04', N'Chuyển khoản', N'Học phí học kỳ 1/2026', '2026-02-04 09:00:00'),
(2, 3, 4500000, 'paid', '2026-02-05', N'Tiền mặt', N'Học phí học kỳ 1/2026', '2026-02-05 10:00:00'),
(3, 3, 3000000, 'paid', '2026-02-05', N'Chuyển khoản', N'Học phí học kỳ 1/2026', '2026-02-05 11:00:00'),
(4, 3, 4500000, 'paid', '2026-02-03', N'Chuyển khoản', N'Học phí học kỳ 1/2026', '2026-02-03 08:00:00'),
(5, 3, 3000000, 'paid', '2026-02-06', N'ATM', N'Học phí học kỳ 1/2026', '2026-02-06 14:00:00'),
(6, 3, 4500000, 'paid', '2026-02-04', N'Chuyển khoản', N'Học phí học kỳ 1/2026', '2026-02-04 10:30:00'),
(7, 3, 3000000, 'paid', '2026-02-05', N'Tiền mặt', N'Học phí học kỳ 1/2026', '2026-02-05 09:00:00'),
(8, 3, 4500000, 'paid', '2026-02-06', N'Chuyển khoản', N'Học phí học kỳ 1/2026', '2026-02-06 08:30:00'),
(9, 3, 3000000, 'paid', '2026-02-07', N'ATM', N'Học phí học kỳ 1/2026', '2026-02-07 13:00:00'),
(10, 3, 4500000, 'paid', '2026-02-05', N'Chuyển khoản', N'Học phí học kỳ 1/2026', '2026-02-05 15:30:00'),
(11, 3, 4500000, 'paid', '2026-02-06', N'Tiền mặt', N'Học phí học kỳ 1/2026', '2026-02-06 11:30:00'),
(12, 3, 3000000, 'pending', NULL, NULL, N'Học phí học kỳ 1/2026', '2026-02-01 08:00:00'),
(13, 3, 4500000, 'paid', '2026-02-07', N'Chuyển khoản', N'Học phí học kỳ 1/2026', '2026-02-07 09:30:00'),
(14, 3, 3000000, 'paid', '2026-02-08', N'ATM', N'Học phí học kỳ 1/2026', '2026-02-08 14:30:00'),
(15, 3, 4500000, 'paid', '2026-02-06', N'Chuyển khoản', N'Học phí học kỳ 1/2026', '2026-02-06 16:00:00'),
(16, 3, 3000000, 'overdue', NULL, NULL, N'Học phí học kỳ 1/2026', '2026-02-01 09:00:00'),
(17, 3, 4500000, 'paid', '2026-02-07', N'Tiền mặt', N'Học phí học kỳ 1/2026', '2026-02-07 10:00:00'),
(18, 3, 3000000, 'paid', '2026-02-08', N'Chuyển khoản', N'Học phí học kỳ 1/2026', '2026-02-08 11:00:00'),
(19, 3, 4500000, 'paid', '2026-02-09', N'ATM', N'Học phí học kỳ 1/2026', '2026-02-09 09:00:00'),
(20, 3, 3000000, 'paid', '2026-02-06', N'Chuyển khoản', N'Học phí học kỳ 1/2026', '2026-02-06 13:30:00'),
(21, 3, 4500000, 'paid', '2026-02-07', N'Tiền mặt', N'Học phí học kỳ 1/2026', '2026-02-07 15:00:00'),
(22, 3, 3000000, 'paid', '2026-02-08', N'Chuyển khoản', N'Học phí học kỳ 1/2026', '2026-02-08 10:30:00'),
(23, 3, 4500000, 'paid', '2026-02-09', N'ATM', N'Học phí học kỳ 1/2026', '2026-02-09 14:00:00'),
(24, 3, 3000000, 'paid', '2026-02-05', N'Chuyển khoản', N'Học phí học kỳ 1/2026', '2026-02-05 12:00:00'),
(25, 3, 4500000, 'paid', '2026-02-06', N'Tiền mặt', N'Học phí học kỳ 1/2026', '2026-02-06 09:30:00'),
(26, 3, 3000000, 'pending', NULL, NULL, N'Học phí học kỳ 1/2026', '2026-02-01 10:00:00'),
(27, 3, 4500000, 'paid', '2026-02-07', N'Chuyển khoản', N'Học phí học kỳ 1/2026', '2026-02-07 11:30:00'),
(28, 3, 3000000, 'paid', '2026-02-08', N'ATM', N'Học phí học kỳ 1/2026', '2026-02-08 13:00:00'),
(29, 3, 4500000, 'paid', '2026-02-09', N'Chuyển khoản', N'Học phí học kỳ 1/2026', '2026-02-09 10:00:00'),
(30, 3, 3000000, 'paid', '2026-02-10', N'Tiền mặt', N'Học phí học kỳ 1/2026', '2026-02-10 09:00:00'),
(31, 3, 4500000, 'paid', '2026-02-06', N'Chuyển khoản', N'Học phí học kỳ 1/2026', '2026-02-06 15:00:00'),
(32, 3, 3000000, 'paid', '2026-02-07', N'ATM', N'Học phí học kỳ 1/2026', '2026-02-07 14:30:00'),
(33, 3, 4500000, 'overdue', NULL, NULL, N'Học phí học kỳ 1/2026', '2026-02-01 11:00:00'),
(34, 3, 3000000, 'paid', '2026-02-08', N'Chuyển khoản', N'Học phí học kỳ 1/2026', '2026-02-08 09:30:00'),
(35, 3, 4500000, 'paid', '2026-02-09', N'Tiền mặt', N'Học phí học kỳ 1/2026', '2026-02-09 15:30:00'),
(36, 3, 3000000, 'paid', '2026-02-10', N'Chuyển khoản', N'Học phí học kỳ 1/2026', '2026-02-10 11:00:00'),
(37, 3, 4500000, 'paid', '2026-02-05', N'ATM', N'Học phí học kỳ 1/2026', '2026-02-05 13:30:00'),
(38, 3, 3000000, 'paid', '2026-02-06', N'Chuyển khoản', N'Học phí học kỳ 1/2026', '2026-02-06 10:00:00'),
(39, 3, 4500000, 'paid', '2026-02-07', N'Tiền mặt', N'Học phí học kỳ 1/2026', '2026-02-07 12:00:00'),
(40, 3, 3000000, 'pending', NULL, NULL, N'Học phí học kỳ 1/2026', '2026-02-01 12:00:00'),
(41, 3, 4500000, 'paid', '2026-02-08', N'Chuyển khoản', N'Học phí học kỳ 1/2026', '2026-02-08 14:00:00'),
(42, 3, 3000000, 'paid', '2026-02-09', N'ATM', N'Học phí học kỳ 1/2026', '2026-02-09 13:00:00'),
(43, 3, 4500000, 'paid', '2026-02-10', N'Chuyển khoản', N'Học phí học kỳ 1/2026', '2026-02-10 10:30:00'),
(44, 3, 3000000, 'paid', '2026-02-06', N'Tiền mặt', N'Học phí học kỳ 1/2026', '2026-02-06 12:30:00'),
(45, 3, 4500000, 'paid', '2026-02-07', N'Chuyển khoản', N'Học phí học kỳ 1/2026', '2026-02-07 16:00:00'),
(46, 3, 3000000, 'paid', '2026-02-08', N'ATM', N'Học phí học kỳ 1/2026', '2026-02-08 11:30:00'),
(47, 3, 4500000, 'paid', '2026-02-09', N'Chuyển khoản', N'Học phí học kỳ 1/2026', '2026-02-09 14:30:00'),
(48, 3, 3000000, 'overdue', NULL, NULL, N'Học phí học kỳ 1/2026', '2026-02-01 13:00:00'),
(49, 3, 4500000, 'paid', '2026-02-10', N'Tiền mặt', N'Học phí học kỳ 1/2026', '2026-02-10 15:00:00'),
(50, 3, 3000000, 'paid', '2026-02-11', N'Chuyển khoản', N'Học phí học kỳ 1/2026', '2026-02-11 09:00:00'),

-- Học kỳ 2 - 2026 (Semester 4) - Tất cả 50 học sinh (trạng thái enrolled)
(1, 4, 4500000, 'paid', '2026-08-04', N'Chuyển khoản', N'Học phí học kỳ 2/2026', '2026-08-04 09:00:00'),
(2, 4, 4500000, 'paid', '2026-08-05', N'Tiền mặt', N'Học phí học kỳ 2/2026', '2026-08-05 10:00:00'),
(3, 4, 3000000, 'paid', '2026-08-05', N'Chuyển khoản', N'Học phí học kỳ 2/2026', '2026-08-05 11:00:00'),
(4, 4, 4500000, 'paid', '2026-08-03', N'Chuyển khoản', N'Học phí học kỳ 2/2026', '2026-08-03 08:00:00'),
(5, 4, 3000000, 'paid', '2026-08-06', N'ATM', N'Học phí học kỳ 2/2026', '2026-08-06 14:00:00'),
(6, 4, 4500000, 'paid', '2026-08-04', N'Chuyển khoản', N'Học phí học kỳ 2/2026', '2026-08-04 10:30:00'),
(7, 4, 3000000, 'overdue', NULL, NULL, N'Học phí học kỳ 2/2026', '2026-08-01 08:00:00'),
(8, 4, 4500000, 'paid', '2026-08-05', N'Tiền mặt', N'Học phí học kỳ 2/2026', '2026-08-05 09:30:00'),
(9, 4, 3000000, 'paid', '2026-08-06', N'Chuyển khoản', N'Học phí học kỳ 2/2026', '2026-08-06 11:00:00'),
(10, 4, 4500000, 'paid', '2026-08-07', N'ATM', N'Học phí học kỳ 2/2026', '2026-08-07 14:00:00'),
(11, 4, 4500000, 'paid', '2026-08-05', N'Chuyển khoản', N'Học phí học kỳ 2/2026', '2026-08-05 15:00:00'),
(12, 4, 3000000, 'pending', NULL, NULL, N'Học phí học kỳ 2/2026', '2026-08-01 09:00:00'),
(13, 4, 4500000, 'paid', '2026-08-06', N'Tiền mặt', N'Học phí học kỳ 2/2026', '2026-08-06 08:00:00'),
(14, 4, 3000000, 'paid', '2026-08-07', N'Chuyển khoản', N'Học phí học kỳ 2/2026', '2026-08-07 10:30:00'),
(15, 4, 4500000, 'paid', '2026-08-08', N'ATM', N'Học phí học kỳ 2/2026', '2026-08-08 09:00:00'),
(16, 4, 3000000, 'paid', '2026-08-06', N'Chuyển khoản', N'Học phí học kỳ 2/2026', '2026-08-06 13:00:00'),
(17, 4, 4500000, 'paid', '2026-08-07', N'Tiền mặt', N'Học phí học kỳ 2/2026', '2026-08-07 11:30:00'),
(18, 4, 3000000, 'paid', '2026-08-08', N'Chuyển khoản', N'Học phí học kỳ 2/2026', '2026-08-08 14:00:00'),
(19, 4, 4500000, 'overdue', NULL, NULL, N'Học phí học kỳ 2/2026', '2026-08-01 10:00:00'),
(20, 4, 3000000, 'paid', '2026-08-09', N'ATM', N'Học phí học kỳ 2/2026', '2026-08-09 09:00:00'),
(21, 4, 4500000, 'paid', '2026-08-06', N'Chuyển khoản', N'Học phí học kỳ 2/2026', '2026-08-06 15:30:00'),
(22, 4, 3000000, 'paid', '2026-08-07', N'Tiền mặt', N'Học phí học kỳ 2/2026', '2026-08-07 13:00:00'),
(23, 4, 4500000, 'paid', '2026-08-08', N'Chuyển khoản', N'Học phí học kỳ 2/2026', '2026-08-08 10:00:00'),
(24, 4, 3000000, 'paid', '2026-08-09', N'ATM', N'Học phí học kỳ 2/2026', '2026-08-09 11:00:00'),
(25, 4, 4500000, 'paid', '2026-08-10', N'Chuyển khoản', N'Học phí học kỳ 2/2026', '2026-08-10 09:00:00'),
(26, 4, 3000000, 'pending', NULL, NULL, N'Học phí học kỳ 2/2026', '2026-08-01 11:00:00'),
(27, 4, 4500000, 'paid', '2026-08-07', N'Tiền mặt', N'Học phí học kỳ 2/2026', '2026-08-07 14:30:00'),
(28, 4, 3000000, 'paid', '2026-08-08', N'Chuyển khoản', N'Học phí học kỳ 2/2026', '2026-08-08 12:00:00'),
(29, 4, 4500000, 'paid', '2026-08-09', N'ATM', N'Học phí học kỳ 2/2026', '2026-08-09 13:30:00'),
(30, 4, 3000000, 'paid', '2026-08-10', N'Chuyển khoản', N'Học phí học kỳ 2/2026', '2026-08-10 10:00:00'),
(31, 4, 4500000, 'paid', '2026-08-08', N'Tiền mặt', N'Học phí học kỳ 2/2026', '2026-08-08 15:00:00'),
(32, 4, 3000000, 'paid', '2026-08-09', N'Chuyển khoản', N'Học phí học kỳ 2/2026', '2026-08-09 14:00:00'),
(33, 4, 4500000, 'overdue', NULL, NULL, N'Học phí học kỳ 2/2026', '2026-08-01 12:00:00'),
(34, 4, 3000000, 'paid', '2026-08-10', N'ATM', N'Học phí học kỳ 2/2026', '2026-08-10 11:30:00'),
(35, 4, 4500000, 'paid', '2026-08-11', N'Chuyển khoản', N'Học phí học kỳ 2/2026', '2026-08-11 09:00:00'),
(36, 4, 3000000, 'paid', '2026-08-09', N'Tiền mặt', N'Học phí học kỳ 2/2026', '2026-08-09 15:30:00'),
(37, 4, 4500000, 'paid', '2026-08-10', N'Chuyển khoản', N'Học phí học kỳ 2/2026', '2026-08-10 13:00:00'),
(38, 4, 3000000, 'paid', '2026-08-11', N'ATM', N'Học phí học kỳ 2/2026', '2026-08-11 10:00:00'),
(39, 4, 4500000, 'paid', '2026-08-12', N'Chuyển khoản', N'Học phí học kỳ 2/2026', '2026-08-12 09:30:00'),
(40, 4, 3000000, 'pending', NULL, NULL, N'Học phí học kỳ 2/2026', '2026-08-01 13:00:00'),
(41, 4, 4500000, 'paid', '2026-08-09', N'Tiền mặt', N'Học phí học kỳ 2/2026', '2026-08-09 16:00:00'),
(42, 4, 3000000, 'paid', '2026-08-10', N'Chuyển khoản', N'Học phí học kỳ 2/2026', '2026-08-10 14:30:00'),
(43, 4, 4500000, 'paid', '2026-08-11', N'ATM', N'Học phí học kỳ 2/2026', '2026-08-11 11:00:00'),
(44, 4, 3000000, 'paid', '2026-08-12', N'Chuyển khoản', N'Học phí học kỳ 2/2026', '2026-08-12 10:30:00'),
(45, 4, 4500000, 'paid', '2026-08-13', N'Tiền mặt', N'Học phí học kỳ 2/2026', '2026-08-13 09:00:00'),
(46, 4, 3000000, 'overdue', NULL, NULL, N'Học phí học kỳ 2/2026', '2026-08-01 14:00:00'),
(47, 4, 4500000, 'paid', '2026-08-10', N'Chuyển khoản', N'Học phí học kỳ 2/2026', '2026-08-10 15:30:00'),
(48, 4, 3000000, 'paid', '2026-08-11', N'ATM', N'Học phí học kỳ 2/2026', '2026-08-11 12:00:00'),
(49, 4, 4500000, 'paid', '2026-08-12', N'Chuyển khoản', N'Học phí học kỳ 2/2026', '2026-08-12 13:30:00'),
(50, 4, 3000000, 'paid', '2026-08-13', N'Tiền mặt', N'Học phí học kỳ 2/2026', '2026-08-13 10:00:00');
GO
-- ============================================================
--  3. SAMPLE QUERIES
-- ============================================================

-- ============================================================
--  PHÂN HỆ 1: QUẢN TRỊ VIÊN (ADMIN) & TỔNG QUAN HỆ THỐNG
-- ============================================================

-- [Nghiệp vụ 1.1] Kiểm tra đăng nhập hợp lệ (ví dụ username 'student_nam')
SELECT user_id, username, role, is_active, created_at
FROM users 
WHERE username = 'student_nam' AND is_active = 1;

-- [Nghiệp vụ 1.2] Xem danh sách tài khoản là Giảng viên (Teacher) và khoa trực thuộc
SELECT u.username, u.role, t.name AS teacher_name, t.email, d.department_name
FROM users u
JOIN teachers t ON u.user_id = t.user_id
JOIN departments d ON t.department_id = d.department_id
WHERE u.role = 'teacher' AND u.is_active = 1;

-- [Nghiệp vụ 1.3] Thống kê số lượng tài khoản theo từng phân quyền (Role)
SELECT role, COUNT(user_id) AS total_users, 
       SUM(CASE WHEN is_active = 1 THEN 1 ELSE 0 END) AS active_users
FROM users
GROUP BY role;

-- [ADMIN-1.1] Thống kê tổng quan toàn hệ thống
SELECT
    (SELECT COUNT(*) FROM users WHERE role = 'student' AND is_active = 1) AS active_students,
    (SELECT COUNT(*) FROM users WHERE role = 'teacher' AND is_active = 1) AS active_teachers,
    (SELECT COUNT(*) FROM users WHERE role = 'admin'   AND is_active = 1) AS active_admins,
    (SELECT COUNT(*) FROM semesters WHERE status = 'active')              AS active_semesters,
    (SELECT COUNT(*) FROM courses c
     JOIN semesters sm ON c.semester_id = sm.semester_id
     WHERE sm.status = 'active')                                          AS courses_this_semester,
    (SELECT ISNULL(SUM(amount), 0)
     FROM payments WHERE status = 'paid')                                 AS total_revenue_all_time;
 
-- [ADMIN-1.2] Thống kê số lượng sinh viên theo từng khoa
SELECT
    d.department_name,
    COUNT(s.student_id)                                          AS total_students,
    COUNT(CASE WHEN s.enrollment_year = YEAR(GETDATE()) THEN 1 END) AS new_students_this_year,
    ROUND(AVG(s.gpa), 2)                                        AS avg_gpa
FROM departments d
LEFT JOIN students s ON d.department_id = s.department_id
GROUP BY d.department_id, d.department_name
ORDER BY total_students DESC;
 
-- [ADMIN-1.3] Phân phối GPA toàn trường (xếp loại học lực)
SELECT
    CASE
        WHEN gpa >= 3.60 THEN N'Xuất sắc (≥ 3.60)'
        WHEN gpa >= 3.20 THEN N'Giỏi (3.20 – 3.59)'
        WHEN gpa >= 2.50 THEN N'Khá  (2.50 – 3.19)'
        WHEN gpa >= 2.00 THEN N'Trung bình (2.00 – 2.49)'
        ELSE                  N'Yếu (< 2.00)'
    END AS hoc_luc,
    COUNT(*) AS so_sinh_vien,
    CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER() AS DECIMAL(5,2)) AS phan_tram
FROM students
WHERE gpa IS NOT NULL
GROUP BY
    CASE
        WHEN gpa >= 3.60 THEN N'Xuất sắc (≥ 3.60)'
        WHEN gpa >= 3.20 THEN N'Giỏi (3.20 – 3.59)'
        WHEN gpa >= 2.50 THEN N'Khá  (2.50 – 3.19)'
        WHEN gpa >= 2.00 THEN N'Trung bình (2.00 – 2.49)'
        ELSE                  N'Yếu (< 2.00)'
    END
ORDER BY MIN(gpa) DESC;
 
-- [ADMIN-2.1] Danh sách tài khoản đăng ký gần đây (30 ngày qua)
SELECT
    u.user_id, u.username, u.role, u.created_at, u.is_active,
    COALESCE(t.name, s.name) AS full_name,
    COALESCE(t.email, s.email) AS email
FROM users u
LEFT JOIN teachers t ON u.user_id = t.user_id AND u.role = 'teacher'
LEFT JOIN students s ON u.user_id = s.user_id AND u.role = 'student'
WHERE u.created_at >= DATEADD(DAY, -30, GETDATE())
ORDER BY u.created_at DESC;
 
-- [ADMIN-2.2] Khoá / Mở khoá tài khoản sinh viên
UPDATE users
SET is_active = 0                    -- 0 = khoá, 1 = mở khoá
WHERE username = 'student_nam';
 
-- [ADMIN-2.3] Danh sách tài khoản bị khoá (cần xử lý)
SELECT
    u.user_id, u.username, u.role, u.created_at,
    COALESCE(t.name, s.name) AS full_name,
    COALESCE(t.email, s.email) AS email
FROM users u
LEFT JOIN teachers t ON u.user_id = t.user_id
LEFT JOIN students s ON u.user_id = s.user_id
WHERE u.is_active = 0
ORDER BY u.role, u.username;
 
-- [ADMIN-2.4] Reset mật khẩu tài khoản (đặt lại hash mới)
UPDATE users
SET password = '$2b$10$newHashValueHere'
WHERE username = 'student_nam';
 
-- [ADMIN-3.1] Tổng quan học kỳ: số môn, số sinh viên ghi danh, tín chỉ trung bình
SELECT
    sem.semester_id, sem.name AS semester_name, sem.status, sem.start_date, sem.end_date,
    COUNT(DISTINCT c.course_id)    AS total_courses,
    SUM(c.credits)                 AS total_credits_offered,
    COUNT(DISTINCT e.student_id)   AS students_enrolled,
    COUNT(e.enroll_id)             AS total_enrollments
FROM semesters sem
LEFT JOIN courses c ON sem.semester_id = c.semester_id
LEFT JOIN enrollments e ON sem.semester_id = e.semester_id
GROUP BY sem.semester_id, sem.name, sem.status, sem.start_date, sem.end_date
ORDER BY sem.start_date DESC;
 
-- [ADMIN-3.2] Mở học kỳ mới
INSERT INTO semesters (name, start_date, end_date, status)
VALUES (N'Học kỳ 1 - 2027', '2027-02-10', '2027-06-20', 'upcoming');
 
-- [ADMIN-3.3] Cập nhật trạng thái học kỳ (ví dụ: kết thúc học kỳ active)
UPDATE semesters
SET status = 'finished'
WHERE status = 'active' AND end_date < CAST(GETDATE() AS DATE);
 
-- [ADMIN-3.4] Các môn học ít sinh viên đăng ký nhất (nguy cơ hủy lớp)
SELECT
    c.course_id, c.course_name, sem.name AS semester, t.name AS teacher, c.credits,
    COUNT(e.student_id) AS enrolled_count
FROM courses c
JOIN semesters sem ON c.semester_id = sem.semester_id
JOIN teachers  t   ON c.teacher_id  = t.teacher_id
LEFT JOIN enrollments e ON c.course_id = e.course_id AND e.status != 'dropped'
WHERE sem.status IN ('active', 'upcoming')
GROUP BY c.course_id, c.course_name, sem.name, t.name, c.credits
HAVING COUNT(e.student_id) < 5
ORDER BY enrolled_count ASC;
 
-- [ADMIN-4.1] Doanh thu học phí theo từng học kỳ
SELECT
    sem.name           AS semester_name,
    COUNT(p.payment_id)  AS total_invoices,
    SUM(CASE WHEN p.status = 'paid'    THEN p.amount ELSE 0 END) AS da_thu,
    SUM(CASE WHEN p.status = 'pending' THEN p.amount ELSE 0 END) AS cho_thu,
    SUM(CASE WHEN p.status = 'overdue' THEN p.amount ELSE 0 END) AS qua_han,
    SUM(p.amount)        AS tong_can_thu,
    CAST(
        SUM(CASE WHEN p.status = 'paid' THEN p.amount ELSE 0 END) * 100.0
        / NULLIF(SUM(p.amount), 0)
    AS DECIMAL(5,2))     AS ti_le_thu_pct
FROM payments p
JOIN semesters sem ON p.semester_id = sem.semester_id
GROUP BY sem.semester_id, sem.name, sem.start_date
ORDER BY sem.start_date DESC;
 
-- [ADMIN-4.2] Danh sách sinh viên nợ học phí quá hạn (cần nhắc nhở)
SELECT
    s.student_id, s.name AS student_name, s.email, s.phone, d.department_name,
    sem.name AS semester, p.amount AS so_tien_no, p.status, p.created_at AS ngay_tao_hoa_don,
    DATEDIFF(DAY, sem.end_date, GETDATE()) AS so_ngay_qua_han
FROM payments p
JOIN students   s   ON p.student_id  = s.student_id
JOIN semesters  sem ON p.semester_id = sem.semester_id
JOIN departments d  ON s.department_id = d.department_id
WHERE p.status IN ('pending', 'overdue')
ORDER BY so_ngay_qua_han DESC, p.amount DESC;
 
-- [ADMIN-4.3] Phương thức thanh toán phổ biến nhất
SELECT
    payment_method, 
    COUNT(*) AS so_giao_dich, 
    SUM(amount) AS tong_tien,
    CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER() AS DECIMAL(5,2)) AS phan_tram
FROM payments
WHERE status = 'paid'
GROUP BY payment_method
ORDER BY so_giao_dich DESC;
-- [ADMIN-4.4] Doanh thu theo tháng trong năm hiện tại
SELECT
    MONTH(payment_date) AS thang,
    COUNT(*)            AS so_giao_dich,
    SUM(amount)         AS doanh_thu
FROM payments
WHERE status = 'paid'
  AND YEAR(payment_date) = YEAR(GETDATE())
GROUP BY MONTH(payment_date)
ORDER BY thang;
 
-- [ADMIN-5.1] Top 10 sinh viên xuất sắc toàn trường (theo GPA)
SELECT TOP 10
    s.student_id, s.name AS student_name, d.department_name, s.enrollment_year, s.gpa,
    COUNT(e.enroll_id) AS tong_mon_hoc,
    RANK() OVER (ORDER BY s.gpa DESC) AS xep_hang
FROM students s
JOIN departments d ON s.department_id = d.department_id
LEFT JOIN enrollments e ON s.student_id = e.student_id AND e.status = 'completed'
GROUP BY s.student_id, s.name, d.department_name, s.enrollment_year, s.gpa
ORDER BY s.gpa DESC;
 
-- [ADMIN-5.2] Sinh viên có nguy cơ học yếu (GPA thấp, cần hỗ trợ)
SELECT
    s.student_id, s.name AS student_name, s.email, s.phone, d.department_name,
    s.enrollment_year, s.gpa,
    COUNT(CASE WHEN e.grade_letter IN ('D','D+','F') THEN 1 END) AS so_mon_yeu
FROM students s
JOIN departments  d ON s.department_id = d.department_id
LEFT JOIN enrollments e ON s.student_id = e.student_id
WHERE s.gpa < 2.50 OR s.gpa IS NULL
GROUP BY s.student_id, s.name, s.email, s.phone, d.department_name, s.enrollment_year, s.gpa
ORDER BY s.gpa ASC;
 
-- [ADMIN-5.3] Tỉ lệ hoàn thành / bỏ học từng môn học
SELECT
    c.course_id, c.course_name, sem.name AS semester, t.name AS teacher,
    COUNT(e.enroll_id)    AS total_registered,
    COUNT(CASE WHEN e.status = 'completed' THEN 1 END)  AS hoan_thanh,
    COUNT(CASE WHEN e.status = 'dropped'   THEN 1 END)  AS bo_hoc,
    COUNT(CASE WHEN e.status = 'enrolled'  THEN 1 END)  AS dang_hoc,
    CAST(
        COUNT(CASE WHEN e.status = 'completed' THEN 1 END) * 100.0
        / NULLIF(COUNT(e.enroll_id), 0)
    AS DECIMAL(5,2)) AS ti_le_hoan_thanh_pct
FROM courses c
JOIN semesters sem ON c.semester_id = sem.semester_id
JOIN teachers  t   ON c.teacher_id  = t.teacher_id
LEFT JOIN enrollments e ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_name, sem.name, t.name
ORDER BY ti_le_hoan_thanh_pct ASC;
 
-- [ADMIN-5.4] Khối lượng giảng dạy của từng giảng viên
SELECT
    t.teacher_id, t.name AS teacher_name, d.department_name,
    COUNT(DISTINCT c.course_id)   AS so_mon_day,
    SUM(c.credits)                AS tong_tin_chi,
    COUNT(DISTINCT e.student_id)  AS tong_sinh_vien_phụ_trách
FROM teachers t
JOIN departments d ON t.department_id = d.department_id
LEFT JOIN courses c ON t.teacher_id = c.teacher_id
LEFT JOIN enrollments e ON c.course_id = e.course_id AND e.status != 'dropped'
GROUP BY t.teacher_id, t.name, d.department_name
ORDER BY so_mon_day DESC, tong_tin_chi DESC;
 
-- [ADMIN-5.5] Thêm giảng viên mới vào hệ thống
INSERT INTO users (username, password, role, is_active)
VALUES ('teacher_new01', '$2b$10$hashNewTeacher', 'teacher', 1);
 
INSERT INTO teachers (name, email, phone, user_id, department_id)
VALUES (N'Nguyễn Văn Mới', 'new.teacher@school.edu.vn', '0900000001', SCOPE_IDENTITY(), 1);
 
-- [ADMIN-5.6] Tìm kiếm sinh viên theo tên / email / số điện thoại
SELECT
    s.student_id, s.name, s.email, s.phone, s.enrollment_year, s.gpa,
    d.department_name, u.username, u.is_active
FROM students s
JOIN departments d ON s.department_id = d.department_id
JOIN users       u ON s.user_id       = u.user_id
WHERE s.name  LIKE N'%Nguyễn%'
   OR s.email LIKE '%nguyen%'
   OR s.phone LIKE '091%';
GO


-- ============================================================
--  PHÂN HỆ 2: SINH VIÊN (STUDENT)
-- ============================================================
-- KHAI BÁO BIẾN (Giả lập sinh viên đang đăng nhập)
DECLARE @student_id INT = 1;

-- [STUDENT-1.1] Xem thông tin hồ sơ cá nhân
SELECT
    s.student_id, s.name AS ho_ten, s.email, s.phone AS so_dien_thoai,
    s.date_of_birth AS ngay_sinh, s.enrollment_year AS nam_nhap_hoc,
    s.gpa AS diem_trung_binh_tich_luy, d.department_name AS ten_khoa,
    u.username, u.is_active AS trang_thai_tai_khoan, u.created_at AS ngay_tao_tai_khoan
FROM students s
JOIN departments d ON s.department_id = d.department_id
JOIN users       u ON s.user_id       = u.user_id
WHERE s.student_id = @student_id;
 
-- [STUDENT-1.2] Cập nhật thông tin liên hệ (số điện thoại)
UPDATE students
SET phone = '0901234567'
WHERE student_id = @student_id;
 
-- [STUDENT-2.1] Xem danh sách môn học đang đăng ký trong học kỳ hiện tại
SELECT
    c.course_id, c.course_name AS ten_mon, c.credits AS tin_chi,
    t.name AS giang_vien, d.department_name AS khoa, sem.name AS hoc_ky,
    e.enrolled_date AS ngay_dang_ky, e.status AS trang_thai, e.score AS diem, e.grade_letter AS xep_loai
FROM enrollments e
JOIN courses    c   ON e.course_id   = c.course_id
JOIN semesters  sem ON e.semester_id = sem.semester_id
JOIN teachers   t   ON c.teacher_id  = t.teacher_id
JOIN departments d  ON c.department_id = d.department_id
WHERE e.student_id  = @student_id
  AND sem.status    = 'active'
ORDER BY c.course_name;
 
-- [STUDENT-2.2] Xem tất cả môn học có thể đăng ký học kỳ tới
SELECT
    c.course_id, c.course_name, c.description, c.credits,
    t.name AS giang_vien, d.department_name AS khoa, sem.name AS hoc_ky,
    COUNT(e2.student_id) AS so_sv_dang_ky
FROM courses c
JOIN semesters  sem ON c.semester_id = sem.semester_id
JOIN teachers   t   ON c.teacher_id  = t.teacher_id
JOIN departments d  ON c.department_id = d.department_id
LEFT JOIN enrollments e2 ON c.course_id = e2.course_id AND e2.status != 'dropped'
WHERE sem.status = 'upcoming'
  AND c.course_id NOT IN (
      SELECT course_id FROM enrollments WHERE student_id = @student_id
  )
GROUP BY c.course_id, c.course_name, c.description, c.credits, t.name, d.department_name, sem.name
ORDER BY c.course_name;
 
-- [STUDENT-2.3] Đăng ký môn học mới
INSERT INTO enrollments (student_id, course_id, semester_id, enrolled_date, status)
SELECT
    @student_id, 7, sem.semester_id, CAST(GETDATE() AS DATE), 'enrolled'
FROM semesters sem
WHERE sem.status = 'upcoming'; 
 
-- [STUDENT-2.4] Huỷ đăng ký môn học
UPDATE enrollments
SET status = 'dropped'
WHERE student_id = @student_id
  AND course_id  = 7
  AND status     = 'enrolled';
 
-- [STUDENT-3.1] Xem bảng điểm toàn bộ theo từng học kỳ
SELECT
    sem.name AS hoc_ky, c.course_name AS ten_mon, c.credits AS tin_chi,
    t.name AS giang_vien, e.score AS diem_so, e.grade_letter AS xep_loai, e.status AS trang_thai
FROM enrollments e
JOIN courses    c   ON e.course_id   = c.course_id
JOIN semesters  sem ON e.semester_id = sem.semester_id
JOIN teachers   t   ON c.teacher_id  = t.teacher_id
WHERE e.student_id = @student_id
ORDER BY sem.start_date, c.course_name;
 
-- [STUDENT-3.2] Tính GPA tích luỹ theo tín chỉ (weighted GPA)
SELECT
    SUM(c.credits * e.score) / NULLIF(SUM(c.credits), 0) AS gpa_tinh_theo_tin_chi,
    SUM(c.credits)                                         AS tong_tin_chi_tich_luy,
    COUNT(e.enroll_id)                                     AS tong_so_mon_hoan_thanh,
    AVG(e.score)                                           AS diem_trung_binh_don_gian
FROM enrollments e
JOIN courses c ON e.course_id = c.course_id
WHERE e.student_id = @student_id
  AND e.status     = 'completed'
  AND e.score IS NOT NULL;
 
-- [STUDENT-3.3] GPA từng học kỳ (theo dõi xu hướng)
SELECT
    sem.name AS hoc_ky, sem.start_date, COUNT(e.enroll_id) AS so_mon, SUM(c.credits) AS so_tin_chi,
    ROUND(SUM(c.credits * e.score) / NULLIF(SUM(c.credits), 0), 2) AS gpa_hoc_ky,
    ROUND(AVG(e.score), 2) AS diem_tb
FROM enrollments e
JOIN courses   c   ON e.course_id   = c.course_id
JOIN semesters sem ON e.semester_id = sem.semester_id
WHERE e.student_id = @student_id AND e.status = 'completed'
GROUP BY sem.semester_id, sem.name, sem.start_date
ORDER BY sem.start_date;
 
-- [STUDENT-3.4] Xếp hạng sinh viên trong cùng khoa
WITH ranking AS (
    SELECT
        s.student_id, s.name, s.gpa, d.department_name,
        RANK() OVER (PARTITION BY s.department_id ORDER BY s.gpa DESC) AS xep_hang_trong_khoa,
        COUNT(*) OVER (PARTITION BY s.department_id)                   AS tong_sv_trong_khoa
    FROM students s
    JOIN departments d ON s.department_id = d.department_id
    WHERE s.gpa IS NOT NULL
)
SELECT * FROM ranking WHERE student_id = @student_id;
 
-- [STUDENT-4.1] Xem tất cả hoá đơn học phí
SELECT
    p.payment_id, sem.name AS hoc_ky, p.amount AS so_tien, p.status AS trang_thai,
    p.payment_date AS ngay_thanh_toan, p.payment_method AS phuong_thuc,
    p.description AS ghi_chu, p.created_at AS ngay_tao_hoa_don
FROM payments p
JOIN semesters sem ON p.semester_id = sem.semester_id
WHERE p.student_id = @student_id
ORDER BY sem.start_date DESC;
 
-- [STUDENT-4.2] Kiểm tra còn nợ học phí không
SELECT
    CASE WHEN COUNT(*) > 0 THEN N'⚠ Còn nợ học phí' ELSE N'✅ Đã thanh toán đầy đủ' END AS trang_thai_hoc_phi,
    COUNT(*) AS so_hoa_don_chua_dong,
    ISNULL(SUM(p.amount), 0) AS tong_tien_con_no
FROM payments p
WHERE p.student_id = @student_id
  AND p.status IN ('pending', 'overdue');
 
-- [STUDENT-4.3] Tóm tắt học phí theo học kỳ
SELECT
    sem.name AS hoc_ky, SUM(p.amount) AS tong_hoc_phi,
    MAX(CASE WHEN p.status = 'paid' THEN p.amount END) AS da_thanh_toan,
    MAX(CASE WHEN p.status IN ('pending','overdue') THEN p.amount END) AS con_no,
    MAX(p.payment_date) AS lan_thanh_toan_cuoi
FROM payments p
JOIN semesters sem ON p.semester_id = sem.semester_id
WHERE p.student_id = @student_id
GROUP BY sem.semester_id, sem.name, sem.start_date -- CHÚ Ý DÒNG NÀY ĐÃ ĐƯỢC FIX
ORDER BY sem.start_date DESC;


-- ============================================================
--  PHÂN HỆ 3: GIẢNG VIÊN (TEACHER)
-- ============================================================
-- KHAI BÁO BIẾN (Giả lập Teacher & Môn học đang chọn)
DECLARE @teacher_id INT = 3;  -- ID của giảng viên Lê Minh Hùng
DECLARE @course_id INT = 3;   -- ID của môn Kinh tế vi mô

-- [TEACHER-1.1] Xem hồ sơ cá nhân giảng viên
SELECT
    t.teacher_id, t.name AS ho_ten, t.email, t.phone,
    d.department_name AS khoa, u.username, u.created_at AS ngay_tao_tai_khoan
FROM teachers t
JOIN departments d ON t.department_id = d.department_id
JOIN users       u ON t.user_id       = u.user_id
WHERE t.teacher_id = @teacher_id;
 
-- [TEACHER-1.2] Danh sách tất cả môn học đang/đã phụ trách
SELECT
    c.course_id,
    c.course_name      AS ten_mon,
    c.credits          AS tin_chi,
    sem.name           AS hoc_ky,
    sem.status         AS trang_thai_hk,
    COUNT(e.student_id) AS si_so_lop
FROM courses c
JOIN semesters sem ON c.semester_id = sem.semester_id
LEFT JOIN enrollments e ON c.course_id = e.course_id AND e.status != 'dropped'
WHERE c.teacher_id = @teacher_id
GROUP BY c.course_id, c.course_name, c.credits, sem.name, sem.status, sem.start_date
ORDER BY sem.start_date DESC;
-- [TEACHER-1.3] Môn học đang giảng dạy học kỳ này
SELECT
    c.course_id, c.course_name, c.credits, c.description,
    sem.name AS hoc_ky, sem.start_date, sem.end_date, COUNT(e.student_id) AS si_so_lop
FROM courses c
JOIN semesters sem ON c.semester_id = sem.semester_id
LEFT JOIN enrollments e ON c.course_id = e.course_id AND e.status != 'dropped'
WHERE c.teacher_id  = @teacher_id AND sem.status = 'active'
GROUP BY c.course_id, c.course_name, c.credits, c.description, sem.name, sem.start_date, sem.end_date;
 
-- [TEACHER-2.1] Danh sách sinh viên trong một lớp cụ thể
SELECT
    s.student_id, s.name AS ho_ten, s.email, s.phone,
    s.enrollment_year AS nam_nhap_hoc, d.department_name AS khoa,
    e.enrolled_date AS ngay_dang_ky, e.status AS trang_thai, e.score AS diem, e.grade_letter AS xep_loai
FROM enrollments e
JOIN students    s ON e.student_id   = s.student_id
JOIN departments d ON s.department_id = d.department_id
JOIN courses     c ON e.course_id    = c.course_id
WHERE c.course_id  = @course_id
  AND c.teacher_id = @teacher_id
  AND e.status    != 'dropped'
ORDER BY s.name;
 
-- [TEACHER-2.2] Tìm kiếm sinh viên trong lớp mình dạy
SELECT DISTINCT
    s.student_id, s.name, s.email, c.course_name
FROM enrollments e
JOIN students s ON e.student_id = s.student_id
JOIN courses  c ON e.course_id  = c.course_id
WHERE c.teacher_id = @teacher_id
  AND (s.name LIKE N'%Nguyễn%' OR s.email LIKE '%nguyen%')
ORDER BY s.name;
 
-- [TEACHER-3.1] Nhập / Cập nhật điểm cho một sinh viên
UPDATE enrollments
SET score = 8.5, grade_letter = 'B+', status = 'completed'
WHERE student_id = 1 
  AND course_id  = @course_id
  AND course_id IN (
      SELECT course_id FROM courses WHERE teacher_id = @teacher_id
  );
 
-- [TEACHER-3.2] Nhập điểm hàng loạt (batch update dạng MERGE)
MERGE enrollments AS target
USING (VALUES
    (1,  @course_id, 8.5,  'B+'),
    (2,  @course_id, 9.0,  'A'),
    (5,  @course_id, 7.2,  'B'),
    (9,  @course_id, 5.5,  'D+'),
    (12, @course_id, 9.5,  'A+')
) AS source (student_id, course_id, score, grade_letter)
ON  target.student_id = source.student_id
AND target.course_id  = source.course_id
WHEN MATCHED AND target.course_id IN (
    SELECT course_id FROM courses WHERE teacher_id = @teacher_id
) THEN
    UPDATE SET
        target.score        = source.score,
        target.grade_letter = source.grade_letter,
        target.status       = 'completed';
 
-- [TEACHER-4.1] Phân phối điểm trong lớp (histogram điểm)
SELECT
    CASE
        WHEN e.score >= 9.0 THEN 'A+ (≥ 9.0)' WHEN e.score >= 8.5 THEN 'A  (8.5 – 8.9)'
        WHEN e.score >= 8.0 THEN 'B+ (8.0 – 8.4)' WHEN e.score >= 7.0 THEN 'B  (7.0 – 7.9)'
        WHEN e.score >= 6.5 THEN 'C+ (6.5 – 6.9)' WHEN e.score >= 5.5 THEN 'C  (5.5 – 6.4)'
        WHEN e.score >= 5.0 THEN 'D+ (5.0 – 5.4)' ELSE 'F  (< 5.0)'
    END AS khung_diem,
    COUNT(*) AS so_sinh_vien,
    CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER() AS DECIMAL(5,2)) AS phan_tram
FROM enrollments e
JOIN courses c ON e.course_id = c.course_id
WHERE c.course_id  = @course_id AND c.teacher_id = @teacher_id AND e.score IS NOT NULL
GROUP BY
    CASE
        WHEN e.score >= 9.0 THEN 'A+ (≥ 9.0)' WHEN e.score >= 8.5 THEN 'A  (8.5 – 8.9)'
        WHEN e.score >= 8.0 THEN 'B+ (8.0 – 8.4)' WHEN e.score >= 7.0 THEN 'B  (7.0 – 7.9)'
        WHEN e.score >= 6.5 THEN 'C+ (6.5 – 6.9)' WHEN e.score >= 5.5 THEN 'C  (5.5 – 6.4)'
        WHEN e.score >= 5.0 THEN 'D+ (5.0 – 5.4)' ELSE 'F  (< 5.0)'
    END
ORDER BY MIN(e.score) DESC;
 
-- [TEACHER-4.2] Tổng kết lớp học: điểm cao nhất, thấp nhất, trung bình, std dev
SELECT
    c.course_name, sem.name AS hoc_ky, COUNT(e.student_id) AS si_so,
    COUNT(CASE WHEN e.score IS NOT NULL THEN 1 END) AS da_co_diem,
    ROUND(MAX(e.score), 2) AS diem_cao_nhat, ROUND(MIN(e.score), 2) AS diem_thap_nhat,
    ROUND(AVG(e.score), 2) AS diem_trung_binh, ROUND(STDEV(e.score), 2) AS do_lech_chuan,
    COUNT(CASE WHEN e.score < 5.0 THEN 1 END) AS so_sv_truot,
    COUNT(CASE WHEN e.score >= 8.0 THEN 1 END) AS so_sv_gioi
FROM enrollments e
JOIN courses   c   ON e.course_id   = c.course_id
JOIN semesters sem ON e.semester_id = sem.semester_id
WHERE c.course_id = @course_id AND c.teacher_id = @teacher_id AND e.status != 'dropped'
GROUP BY c.course_name, sem.name;
 
-- [TEACHER-4.3] Danh sách sinh viên có điểm thấp (nguy cơ trượt môn)
SELECT
    s.student_id, s.name AS ho_ten, s.email, s.phone,
    e.score AS diem_hien_tai, e.grade_letter AS xep_loai, N'Cần hỗ trợ thêm' AS ghi_chu
FROM enrollments e
JOIN students s ON e.student_id = s.student_id
JOIN courses  c ON e.course_id  = c.course_id
WHERE c.course_id = @course_id AND c.teacher_id = @teacher_id
  AND (e.score < 5.0 OR e.score IS NULL) AND e.status != 'dropped'
ORDER BY e.score ASC;
 
-- [TEACHER-4.4] So sánh hiệu suất giữa các lớp mình dạy qua các học kỳ
SELECT
    c.course_name,
    sem.name           AS hoc_ky,
    COUNT(e.student_id)                               AS si_so,
    ROUND(AVG(e.score), 2)                            AS diem_tb,
    COUNT(CASE WHEN e.grade_letter IN ('A+','A') THEN 1 END) AS so_xuat_sac,
    COUNT(CASE WHEN e.score < 5.0               THEN 1 END) AS so_truot
FROM enrollments e
JOIN courses   c   ON e.course_id   = c.course_id
JOIN semesters sem ON e.semester_id = sem.semester_id
WHERE c.teacher_id = @teacher_id
  AND e.status     = 'completed'
GROUP BY c.course_id, c.course_name, sem.semester_id, sem.name, sem.start_date
ORDER BY sem.start_date DESC, c.course_name;
-- [TEACHER-4.5] Tải danh sách điểm lớp (xuất báo cáo)
SELECT
    ROW_NUMBER() OVER (ORDER BY s.name) AS stt,
    s.student_id AS ma_sv, s.name AS ho_ten, c.course_name AS ten_mon,
    c.credits AS tin_chi, sem.name AS hoc_ky, e.score AS diem,
    e.grade_letter AS xep_loai, e.status AS ket_qua
FROM enrollments e
JOIN students  s   ON e.student_id  = s.student_id
JOIN courses   c   ON e.course_id   = c.course_id
JOIN semesters sem ON e.semester_id = sem.semester_id
WHERE c.course_id  = @course_id AND c.teacher_id = @teacher_id
ORDER BY s.name;
GO

-- ============================================================
--  PHÂN HỆ 4: CÁC NGHIỆP VỤ TRA CỨU CHUNG KHÁC
-- ============================================================

-- [Tra cứu Chung 1] Tra cứu hồ sơ đầy đủ của 1 sinh viên cụ thể
SELECT s.student_id, s.name AS student_name, s.email, s.phone, 
       s.date_of_birth, s.enrollment_year, d.department_name
FROM students s
JOIN departments d ON s.department_id = d.department_id
WHERE s.name = N'Lê Văn Nam';

-- [Tra cứu Chung 2] Xem danh sách tất cả sinh viên thuộc khoa CNTT
SELECT s.name, s.email, s.enrollment_year
FROM students s
JOIN departments d ON s.department_id = d.department_id
WHERE d.department_name = N'Công nghệ thông tin'
ORDER BY s.enrollment_year DESC;

-- [Tra cứu Chung 3] Xem danh sách các môn học (Courses) đang mở trong một học kỳ
SELECT c.course_id, c.course_name, c.credits, t.name AS lecturer, d.department_name
FROM courses c
JOIN teachers t ON c.teacher_id = t.teacher_id
JOIN departments d ON c.department_id = d.department_id
JOIN semesters sem ON c.semester_id = sem.semester_id
WHERE sem.name = N'Học kỳ 1 - 2026';

-- [Tra cứu Chung 4] Xem danh sách các môn mà 1 sinh viên đang đăng ký học
SELECT s.name AS student, c.course_name, sem.name AS semester, e.enrolled_date, e.status
FROM enrollments e
JOIN students s ON e.student_id = s.student_id
JOIN courses c ON e.course_id = c.course_id
JOIN semesters sem ON e.semester_id = sem.semester_id
WHERE s.name = N'Đỗ Minh Tuấn' AND e.status = 'enrolled';

-- [Tra cứu Chung 5] Thống kê tình trạng sĩ số của các môn học để xem xét mở lớp
SELECT c.course_name, sem.name AS semester, COUNT(e.student_id) AS total_enrolled_students
FROM courses c
JOIN semesters sem ON c.semester_id = sem.semester_id
LEFT JOIN enrollments e ON c.course_id = e.course_id
GROUP BY c.course_name, sem.name
ORDER BY total_enrolled_students DESC;

-- [Tra cứu Chung 6] Danh sách sinh viên trong 1 lớp cụ thể (VD: Lập trình Python cơ bản)
SELECT s.student_id, s.name AS student_name, s.email, e.status
FROM enrollments e
JOIN students s ON e.student_id = s.student_id
JOIN courses c ON e.course_id = c.course_id
WHERE c.course_name = N'Lập trình Python cơ bản';

-- [Tra cứu Chung 7] Xem bảng điểm tổng kết (score & grade_letter) của 1 môn học
SELECT s.name AS student_name, c.course_name, e.score, e.grade_letter, e.status
FROM enrollments e
JOIN students s ON e.student_id = s.student_id
JOIN courses c ON e.course_id = c.course_id
WHERE e.status = 'completed' AND c.course_name = N'Lập trình Python cơ bản'
ORDER BY e.score DESC;

-- [Tra cứu Chung 8] Cập nhật tính toán sơ bộ điểm trung bình (GPA) dựa trên môn đã hoàn thành
SELECT s.name AS student_name, 
       ROUND(AVG(e.score), 2) AS calculated_average_score
FROM enrollments e
JOIN students s ON e.student_id = s.student_id
WHERE e.status = 'completed'
GROUP BY s.name;

-- [Tra cứu Chung 9] Tra cứu lịch sử thanh toán học phí của sinh viên
SELECT s.name AS student_name, sem.name AS semester, 
       p.amount, p.status, p.payment_date, p.payment_method
FROM payments p
JOIN students s ON p.student_id = s.student_id
JOIN semesters sem ON p.semester_id = sem.semester_id
ORDER BY sem.start_date, s.name;

-- [Tra cứu Chung 10] Danh sách sinh viên còn nợ học phí (Đang pending hoặc overdue)
SELECT s.name AS student_name, sem.name AS semester, p.amount, p.status, p.description
FROM payments p
JOIN students s ON p.student_id = s.student_id
JOIN semesters sem ON p.semester_id = sem.semester_id
WHERE p.status IN ('pending', 'overdue')
ORDER BY sem.start_date;
GO