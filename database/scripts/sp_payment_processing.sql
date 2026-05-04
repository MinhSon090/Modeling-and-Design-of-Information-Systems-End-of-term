-- ==========================================================================================
-- MODULE: sp_payment_processing.sql
-- DESCRIPTION: Stored Procedures for recording and tracking payments.
-- ==========================================================================================

-- CREATE: Create Payment Request
IF OBJECT_ID('sp_create_payment_request', 'P') IS NOT NULL DROP PROCEDURE sp_create_payment_request;
GO
CREATE PROCEDURE sp_create_payment_request
    @StudentID INT,
    @SemesterID INT,
    @Amount FLOAT,
    @Description NVARCHAR(MAX),
    @NewPaymentID INT OUTPUT
AS
BEGIN
    INSERT INTO payments (student_id, semester_id, amount, status, description, created_at)
    VALUES (@StudentID, @SemesterID, @Amount, 'pending', @Description, GETDATE());

    SET @NewPaymentID = SCOPE_IDENTITY();
END;
GO

-- UPDATE: Mark Payment As Paid
IF OBJECT_ID('sp_process_payment', 'P') IS NOT NULL DROP PROCEDURE sp_process_payment;
GO
CREATE PROCEDURE sp_process_payment
    @PaymentID INT,
    @PaymentMethod NVARCHAR(100),
    @Status VARCHAR(50) -- generally 'paid', could be 'failed'
AS
BEGIN
    UPDATE payments
    SET 
        status = @Status,
        payment_date = GETDATE(),
        payment_method = @PaymentMethod
    WHERE payment_id = @PaymentID;
END;
GO

-- READ: Get Student Payments
IF OBJECT_ID('sp_get_student_payments', 'P') IS NOT NULL DROP PROCEDURE sp_get_student_payments;
GO
CREATE PROCEDURE sp_get_student_payments
    @StudentID INT
AS
BEGIN
    SELECT p.payment_id, s.name AS semester_name, p.amount, p.status, p.payment_date, p.payment_method
    FROM payments p
    JOIN semesters s ON p.semester_id = s.semester_id
    WHERE p.student_id = @StudentID;
END;
GO
