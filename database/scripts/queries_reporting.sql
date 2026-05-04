-- ==========================================================================================
-- MODULE: queries_reporting.sql
-- DESCRIPTION: Complex SELECT queries wrapped as Stored Procedures or Views for reporting.
-- ==========================================================================================

-- GET: Student Transcript
IF OBJECT_ID('sp_get_student_transcript', 'P') IS NOT NULL DROP PROCEDURE sp_get_student_transcript;
GO
CREATE PROCEDURE sp_get_student_transcript
    @StudentID INT
AS
BEGIN
    SELECT 
        c.course_name,
        c.credits,
        sm.name AS semester_name,
        e.enrolled_date,
        e.status,
        e.score,
        e.grade_letter
    FROM enrollments e
    JOIN courses c ON e.course_id = c.course_id
    JOIN semesters sm ON e.semester_id = sm.semester_id
    WHERE e.student_id = @StudentID
    ORDER BY sm.start_date, c.course_name;
END;
GO

-- GET: Class Roster
IF OBJECT_ID('sp_get_class_roster', 'P') IS NOT NULL DROP PROCEDURE sp_get_class_roster;
GO
CREATE PROCEDURE sp_get_class_roster
    @CourseID INT,
    @SemesterID INT
AS
BEGIN
    SELECT 
        e.enroll_id,
        s.student_id,
        s.name AS student_name,
        d.department_name,
        e.status,
        e.enrolled_date
    FROM enrollments e
    JOIN students s ON e.student_id = s.student_id
    JOIN departments d ON s.department_id = d.department_id
    WHERE e.course_id = @CourseID AND e.semester_id = @SemesterID
    ORDER BY s.name;
END;
GO

-- GET: Top Students by GPA
IF OBJECT_ID('sp_get_top_students', 'P') IS NOT NULL DROP PROCEDURE sp_get_top_students;
GO
CREATE PROCEDURE sp_get_top_students
    @Limit INT = 10
AS
BEGIN
    SELECT TOP (@Limit)
        s.student_id,
        s.name,
        d.department_name,
        s.gpa
    FROM students s
    JOIN departments d ON s.department_id = d.department_id
    WHERE s.gpa IS NOT NULL
    ORDER BY s.gpa DESC;
END;
GO
