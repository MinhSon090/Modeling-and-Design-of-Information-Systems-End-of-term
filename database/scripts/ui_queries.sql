-- ==========================================================================================
-- MODULE: ui_queries.sql
-- DESCRIPTION: Stored Procedures for the Frontend User Interface Rendering.
-- ==========================================================================================

-- GET: Active Semester
IF OBJECT_ID('sp_get_active_semester', 'P') IS NOT NULL DROP PROCEDURE sp_get_active_semester;
GO
CREATE PROCEDURE sp_get_active_semester
AS
BEGIN
    SELECT TOP 1 semester_id, name 
    FROM semesters 
    WHERE status = 'active' 
    ORDER BY start_date DESC;
END;
GO

-- GET: Latest Semester (Fallback)
IF OBJECT_ID('sp_get_latest_semester', 'P') IS NOT NULL DROP PROCEDURE sp_get_latest_semester;
GO
CREATE PROCEDURE sp_get_latest_semester
AS
BEGIN
    SELECT TOP 1 semester_id, name 
    FROM semesters 
    ORDER BY start_date DESC;
END;
GO

-- GET: Verify MFA User Login
IF OBJECT_ID('sp_verify_mfa_user_login', 'P') IS NOT NULL DROP PROCEDURE sp_verify_mfa_user_login;
GO
CREATE PROCEDURE sp_verify_mfa_user_login
    @Email VARCHAR(150)
AS
BEGIN
    SELECT 'student' AS role, s.student_id AS entity_id, s.name, s.email 
    FROM students s WHERE s.email = @Email 
    UNION ALL 
    SELECT 'teacher' AS role, t.teacher_id AS entity_id, t.name, t.email 
    FROM teachers t WHERE t.email = @Email;
END;
GO

-- GET: Student Dashboard Info
IF OBJECT_ID('sp_get_student_dashboard_summary', 'P') IS NOT NULL DROP PROCEDURE sp_get_student_dashboard_summary;
GO
CREATE PROCEDURE sp_get_student_dashboard_summary
    @StudentID INT
AS
BEGIN
    SELECT 
        s.student_id, 
        s.name, 
        s.gpa, 
        d.department_name,
        (SELECT ISNULL(SUM(c.credits), 0) 
         FROM enrollments e 
         JOIN courses c ON e.course_id = c.course_id 
         WHERE e.student_id = s.student_id) AS total_credits
    FROM students s 
    JOIN departments d ON s.department_id = d.department_id 
    WHERE s.student_id = @StudentID;
END;
GO

-- GET: Student Schedule
IF OBJECT_ID('sp_get_student_schedule', 'P') IS NOT NULL DROP PROCEDURE sp_get_student_schedule;
GO
CREATE PROCEDURE sp_get_student_schedule
    @StudentID INT
AS
BEGIN
    SELECT 
        c.course_name, 
        sem.name AS semester_name, 
        e.status 
    FROM enrollments e 
    JOIN courses c ON e.course_id = c.course_id 
    JOIN semesters sem ON e.semester_id = sem.semester_id 
    WHERE e.student_id = @StudentID AND e.status IN ('enrolled', 'completed');
END;
GO

-- GET: Teacher Dashboard Stats
IF OBJECT_ID('sp_get_teacher_dashboard_stats', 'P') IS NOT NULL DROP PROCEDURE sp_get_teacher_dashboard_stats;
GO
CREATE PROCEDURE sp_get_teacher_dashboard_stats
    @TeacherID INT
AS
BEGIN
    DECLARE @CoursesCount INT;
    DECLARE @StudentsCount INT;

    SELECT @CoursesCount = COUNT(*) 
    FROM courses 
    WHERE teacher_id = @TeacherID;

    SELECT @StudentsCount = COUNT(DISTINCT e.student_id) 
    FROM enrollments e 
    JOIN courses c ON e.course_id = c.course_id 
    WHERE c.teacher_id = @TeacherID AND e.status = 'enrolled';

    SELECT @CoursesCount AS courses_count, @StudentsCount AS students_count;
END;
GO

-- GET: Available Courses for Enrollment
IF OBJECT_ID('sp_get_available_courses_for_enrollment', 'P') IS NOT NULL DROP PROCEDURE sp_get_available_courses_for_enrollment;
GO
CREATE PROCEDURE sp_get_available_courses_for_enrollment
    @SemesterID INT
AS
BEGIN
    SELECT 
        c.course_id, 
        c.course_name, 
        c.credits, 
        COUNT(e.enroll_id) AS enrolled_count 
    FROM courses c 
    LEFT JOIN enrollments e ON c.course_id = e.course_id AND c.semester_id = e.semester_id 
    WHERE c.semester_id = @SemesterID 
    GROUP BY c.course_id, c.course_name, c.credits;
END;
GO

-- GET: Teacher Academic Course (First available)
IF OBJECT_ID('sp_get_teacher_academic_course', 'P') IS NOT NULL DROP PROCEDURE sp_get_teacher_academic_course;
GO
CREATE PROCEDURE sp_get_teacher_academic_course
    @SemesterID INT,
    @TeacherID INT
AS
BEGIN
    SELECT TOP 1 c.course_id, c.course_name 
    FROM courses c 
    WHERE c.semester_id = @SemesterID AND c.teacher_id = @TeacherID 
    ORDER BY c.course_id;
END;
GO

-- GET: Academic Course Students
IF OBJECT_ID('sp_get_academic_course_students', 'P') IS NOT NULL DROP PROCEDURE sp_get_academic_course_students;
GO
CREATE PROCEDURE sp_get_academic_course_students
    @CourseID INT
AS
BEGIN
    SELECT 
        s.student_id, 
        s.name AS student_name, 
        ISNULL(e.score, 0) AS score, 
        e.status
    FROM enrollments e 
    JOIN students s ON e.student_id = s.student_id 
    WHERE e.course_id = @CourseID;
END;
GO

-- GET: Admin Dashboard Stats
IF OBJECT_ID('sp_get_admin_dashboard_stats', 'P') IS NOT NULL DROP PROCEDURE sp_get_admin_dashboard_stats;
GO
CREATE PROCEDURE sp_get_admin_dashboard_stats
AS
BEGIN
    DECLARE @TotalStudents INT;
    DECLARE @TotalTeachers INT;
    DECLARE @TotalCourses INT;
    DECLARE @TotalEnrollments INT;
    DECLARE @PendingPayments INT;

    SELECT @TotalStudents = COUNT(*) FROM students;
    SELECT @TotalTeachers = COUNT(*) FROM teachers;
    SELECT @TotalCourses = COUNT(*) FROM courses;
    SELECT @TotalEnrollments = COUNT(*) FROM enrollments;
    SELECT @PendingPayments = COUNT(*) FROM payments WHERE status IN ('pending', 'overdue');

    SELECT 
        @TotalStudents AS total_students,
        @TotalTeachers AS total_teachers,
        @TotalCourses AS total_courses,
        @TotalEnrollments AS total_enrollments,
        @PendingPayments AS pending_payments;
END;
GO
