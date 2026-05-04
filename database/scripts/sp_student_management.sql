-- ==========================================================================================
-- MODULE: sp_student_management.sql
-- DESCRIPTION: Stored Procedures for Student CRUD operations.
-- ==========================================================================================

-- CREATE: Add a new student
IF OBJECT_ID('sp_add_student', 'P') IS NOT NULL DROP PROCEDURE sp_add_student;
GO
CREATE PROCEDURE sp_add_student
    @Name NVARCHAR(150),
    @Email VARCHAR(150),
    @Phone VARCHAR(20),
    @DateOfBirth DATE,
    @EnrollmentYear INT,
    @UserID INT,
    @DepartmentID INT,
    @NewStudentID INT OUTPUT
AS
BEGIN
    INSERT INTO students (name, email, phone, date_of_birth, enrollment_year, user_id, department_id, created_at)
    VALUES (@Name, @Email, @Phone, @DateOfBirth, @EnrollmentYear, @UserID, @DepartmentID, GETDATE());

    SET @NewStudentID = SCOPE_IDENTITY();
END;
GO

-- READ: Get student details by ID
IF OBJECT_ID('sp_get_student_by_id', 'P') IS NOT NULL DROP PROCEDURE sp_get_student_by_id;
GO
CREATE PROCEDURE sp_get_student_by_id
    @StudentID INT
AS
BEGIN
    SELECT s.student_id, s.name, s.email, s.phone, s.date_of_birth, s.enrollment_year, s.gpa, d.department_name
    FROM students s
    JOIN departments d ON s.department_id = d.department_id
    WHERE s.student_id = @StudentID;
END;
GO

-- UPDATE: Update student contact info
IF OBJECT_ID('sp_update_student_contact', 'P') IS NOT NULL DROP PROCEDURE sp_update_student_contact;
GO
CREATE PROCEDURE sp_update_student_contact
    @StudentID INT,
    @Email VARCHAR(150),
    @Phone VARCHAR(20)
AS
BEGIN
    UPDATE students
    SET email = @Email, phone = @Phone
    WHERE student_id = @StudentID;
END;
GO

-- DELETE / DEACTIVATE : Usually we deactivate the linked user account rather than hard deleting the student record
IF OBJECT_ID('sp_deactivate_student_account', 'P') IS NOT NULL DROP PROCEDURE sp_deactivate_student_account;
GO
CREATE PROCEDURE sp_deactivate_student_account
    @StudentID INT
AS
BEGIN
    DECLARE @UserID INT;
    SELECT @UserID = user_id FROM students WHERE student_id = @StudentID;

    IF @UserID IS NOT NULL
    BEGIN
        UPDATE users SET is_active = 0 WHERE user_id = @UserID;
    END
END;
GO
