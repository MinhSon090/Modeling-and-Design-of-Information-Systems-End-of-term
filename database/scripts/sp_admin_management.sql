-- ==========================================================================================
-- MODULE: sp_admin_management.sql
-- DESCRIPTION: Stored Procedures for Admin System Management
-- ==========================================================================================

-- GET: List all Students with details
IF OBJECT_ID('sp_get_all_students', 'P') IS NOT NULL DROP PROCEDURE sp_get_all_students;
GO
CREATE PROCEDURE sp_get_all_students
AS
BEGIN
    SELECT 
        s.student_id, s.name, s.email, s.phone, 
        s.date_of_birth, s.enrollment_year, s.gpa, 
        d.department_name, u.is_active
    FROM students s
    JOIN departments d ON s.department_id = d.department_id
    JOIN users u ON s.user_id = u.user_id
    ORDER BY s.name;
END;
GO

-- GET: List all Teachers with details
IF OBJECT_ID('sp_get_all_teachers', 'P') IS NOT NULL DROP PROCEDURE sp_get_all_teachers;
GO
CREATE PROCEDURE sp_get_all_teachers
AS
BEGIN
    SELECT 
        t.teacher_id, t.name, t.email, t.phone,
        d.department_name, u.is_active
    FROM teachers t
    JOIN departments d ON t.department_id = d.department_id
    JOIN users u ON t.user_id = u.user_id
    ORDER BY t.name;
END;
GO

-- GET: List all Courses with details
IF OBJECT_ID('sp_get_all_courses', 'P') IS NOT NULL DROP PROCEDURE sp_get_all_courses;
GO
CREATE PROCEDURE sp_get_all_courses
AS
BEGIN
    SELECT 
        c.course_id, c.course_name, c.credits, 
        t.name AS teacher_name, d.department_name,
        sem.name AS semester_name, 
        COUNT(e.enroll_id) AS enrolled_count
    FROM courses c
    JOIN teachers t ON c.teacher_id = t.teacher_id
    JOIN departments d ON c.department_id = d.department_id
    JOIN semesters sem ON c.semester_id = sem.semester_id
    LEFT JOIN enrollments e ON c.course_id = e.course_id
    GROUP BY c.course_id, c.course_name, c.credits, t.name, d.department_name, sem.name, sem.start_date
    ORDER BY sem.start_date DESC, c.course_name;
END;
GO

-- GET: List all Payments with details
IF OBJECT_ID('sp_get_all_payments', 'P') IS NOT NULL DROP PROCEDURE sp_get_all_payments;
GO
CREATE PROCEDURE sp_get_all_payments
AS
BEGIN
    SELECT 
        p.payment_id, s.name AS student_name, s.email,
        sem.name AS semester_name, p.amount, p.status,
        p.payment_date, p.payment_method, p.created_at
    FROM payments p
    JOIN students s ON p.student_id = s.student_id
    JOIN semesters sem ON p.semester_id = sem.semester_id
    ORDER BY p.created_at DESC;
END;
GO

-- UPDATE: Change Student Department
IF OBJECT_ID('sp_update_student_department', 'P') IS NOT NULL DROP PROCEDURE sp_update_student_department;
GO
CREATE PROCEDURE sp_update_student_department
    @StudentID INT,
    @DepartmentID INT
AS
BEGIN
    UPDATE students
    SET department_id = @DepartmentID
    WHERE student_id = @StudentID;
END;
GO

-- GET: Student Profile Details (for editing)
IF OBJECT_ID('sp_get_student_profile', 'P') IS NOT NULL DROP PROCEDURE sp_get_student_profile;
GO
CREATE PROCEDURE sp_get_student_profile
    @StudentID INT
AS
BEGIN
    SELECT 
        s.student_id, s.name, s.email, s.phone, 
        s.date_of_birth, s.enrollment_year, s.gpa,
        s.department_id, d.department_name, 
        u.username, u.role, u.is_active
    FROM students s
    JOIN departments d ON s.department_id = d.department_id
    JOIN users u ON s.user_id = u.user_id
    WHERE s.student_id = @StudentID;
END;
GO

-- GET: Teacher Profile Details (for editing)
IF OBJECT_ID('sp_get_teacher_profile', 'P') IS NOT NULL DROP PROCEDURE sp_get_teacher_profile;
GO
CREATE PROCEDURE sp_get_teacher_profile
    @TeacherID INT
AS
BEGIN
    SELECT 
        t.teacher_id, t.name, t.email, t.phone,
        t.department_id, d.department_name,
        u.username, u.role, u.is_active
    FROM teachers t
    JOIN departments d ON t.department_id = d.department_id
    JOIN users u ON t.user_id = u.user_id
    WHERE t.teacher_id = @TeacherID;
END;
GO

-- UPDATE: Teacher Info
IF OBJECT_ID('sp_update_teacher_info', 'P') IS NOT NULL DROP PROCEDURE sp_update_teacher_info;
GO
CREATE PROCEDURE sp_update_teacher_info
    @TeacherID INT,
    @Email VARCHAR(150),
    @Phone VARCHAR(20)
AS
BEGIN
    UPDATE teachers
    SET email = @Email, phone = @Phone
    WHERE teacher_id = @TeacherID;
END;
GO

-- GET: All Departments (for dropdowns)
IF OBJECT_ID('sp_get_all_departments', 'P') IS NOT NULL DROP PROCEDURE sp_get_all_departments;
GO
CREATE PROCEDURE sp_get_all_departments
AS
BEGIN
    SELECT department_id, department_name
    FROM departments
    ORDER BY department_name;
END;
GO

-- GET: All Semesters (for dropdowns)
IF OBJECT_ID('sp_get_all_semesters', 'P') IS NOT NULL DROP PROCEDURE sp_get_all_semesters;
GO
CREATE PROCEDURE sp_get_all_semesters
AS
BEGIN
    SELECT semester_id, name
    FROM semesters
    ORDER BY start_date DESC;
END;
GO
