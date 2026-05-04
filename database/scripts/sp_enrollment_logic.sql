-- ==========================================================================================
-- MODULE: sp_enrollment_logic.sql
-- DESCRIPTION: Stored Procedures for enrolling students and handling grades.
-- ==========================================================================================

-- CREATE: Enroll a student in a course
IF OBJECT_ID('sp_enroll_student', 'P') IS NOT NULL DROP PROCEDURE sp_enroll_student;
GO
CREATE PROCEDURE sp_enroll_student
    @StudentID INT,
    @CourseID INT,
    @SemesterID INT,
    @NewEnrollID INT OUTPUT
AS
BEGIN
    -- Check if already enrolled to prevent duplicates
    IF NOT EXISTS (SELECT 1 FROM enrollments WHERE student_id = @StudentID AND course_id = @CourseID AND semester_id = @SemesterID)
    BEGIN
        INSERT INTO enrollments (student_id, course_id, semester_id, enrolled_date, status)
        VALUES (@StudentID, @CourseID, @SemesterID, GETDATE(), 'enrolled');

        SET @NewEnrollID = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        -- Already enrolled
        SET @NewEnrollID = -1;
    END
END;
GO

-- UPDATE: Update Midterm and Final Scores, Calculate Final Score and GPA
IF OBJECT_ID('sp_update_student_scores', 'P') IS NOT NULL DROP PROCEDURE sp_update_student_scores;
GO
CREATE PROCEDURE sp_update_student_scores
    @EnrollID INT,
    @MidtermScore FLOAT = NULL,
    @FinalScore FLOAT = NULL,
    @GradeLetter VARCHAR(5) = NULL
AS
BEGIN
    DECLARE @StudentID INT;
    DECLARE @CalculatedScore FLOAT;

    -- Update Enrollment Record with Midterm and Final scores
    UPDATE enrollments 
    SET midterm_score = ISNULL(@MidtermScore, midterm_score),
        final_score = ISNULL(@FinalScore, final_score),
        status = 'completed'
    WHERE enroll_id = @EnrollID;

    -- Calculate final score: (Midterm 40% + Final 60%)
    SELECT @CalculatedScore = ROUND(
        ISNULL(midterm_score, 0) * 0.4 + ISNULL(final_score, 0) * 0.6,
        2
    )
    FROM enrollments 
    WHERE enroll_id = @EnrollID;

    -- Update score and grade_letter
    UPDATE enrollments 
    SET score = @CalculatedScore, grade_letter = @GradeLetter
    WHERE enroll_id = @EnrollID;

    -- Get Student ID for GPA update
    SELECT @StudentID = student_id FROM enrollments WHERE enroll_id = @EnrollID;

    -- Recalculate GPA for Student using weighted average (Score * Credits) / Total Credits
    IF @StudentID IS NOT NULL
    BEGIN
        UPDATE students 
        SET gpa = (
            SELECT ROUND(
                ISNULL(SUM(e.score * c.credits), 0) / NULLIF(SUM(c.credits), 0), 
                2
            )
            FROM enrollments e
            JOIN courses c ON e.course_id = c.course_id
            WHERE e.student_id = @StudentID AND e.score IS NOT NULL
        )
        WHERE student_id = @StudentID;
    END
END;
GO

-- UPDATE: Process final grade and calculate GPA (kept for backward compatibility)
IF OBJECT_ID('sp_process_final_grade', 'P') IS NOT NULL DROP PROCEDURE sp_process_final_grade;
GO
CREATE PROCEDURE sp_process_final_grade
    @EnrollID INT,
    @Score FLOAT,
    @GradeLetter VARCHAR(5)
AS
BEGIN
    DECLARE @StudentID INT;

    -- Update Enrollment Record
    UPDATE enrollments 
    SET score = @Score, grade_letter = @GradeLetter, status = 'completed'
    WHERE enroll_id = @EnrollID;

    -- Get Student ID for GPA update
    SELECT @StudentID = student_id FROM enrollments WHERE enroll_id = @EnrollID;

    -- Recalculate GPA for Student using weighted average (Score * Credits) / Total Credits
    IF @StudentID IS NOT NULL
    BEGIN
        UPDATE students 
        SET gpa = (
            SELECT ROUND(
                ISNULL(SUM(e.score * c.credits), 0) / NULLIF(SUM(c.credits), 0), 
                2
            )
            FROM enrollments e
            JOIN courses c ON e.course_id = c.course_id
            WHERE e.student_id = @StudentID AND e.score IS NOT NULL
        )
        WHERE student_id = @StudentID;
    END
END;
GO
