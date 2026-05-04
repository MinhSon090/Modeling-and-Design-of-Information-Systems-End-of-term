# Database Integration Manual for Backend Team

Welcome to the Database Integration Manual. This document provides complete details on the SQL Stored Procedures available for the Python Flask Backend to invoke via `pyodbc` or `SQLAlchemy`.

## 1. Available SQL Scripts

The following SQL scripts contain the Stored Procedures for Data Retrieval and Manipulation. They must be executed on the database during initialization to make the Stored Procedures available to the Backend.

- `sp_student_management.sql`: Handles creating, updating, and deactivating students.
- `sp_enrollment_logic.sql`: Handles enrolling students into courses and finalizing grades securely.
- `sp_payment_processing.sql`: Manages payment requests and payment confirmations.
- `queries_reporting.sql`: Contains complex JOIN queries (Transcripts, Class Rosters, Top GPAs) wrapped in stored procedures.
- `ui_queries.sql`: UI-specific queries for dashboard rendering and page views.
- `sp_admin_management.sql`: Admin management procedures for students, teachers, courses, and payments.

---

## 2. Stored Procedures Dictionary & Invocation Guide

### Student Management

#### `sp_add_student`
- **Purpose**: Creates a new student record and returns the new Student ID.
- **Input Parameters**:
  - `@Name` (NVARCHAR)
  - `@Email` (VARCHAR)
  - `@Phone` (VARCHAR)
  - `@DateOfBirth` (DATE) - *Format: 'YYYY-MM-DD'*
  - `@EnrollmentYear` (INT)
  - `@UserID` (INT) - *The ID of the user account mapped to this student*
  - `@DepartmentID` (INT)
- **Output / Returns**: `@NewStudentID` (INT OUTPUT)
- **How to Call**:
  ```python
  cursor.execute("{CALL sp_add_student (?, ?, ?, ?, ?, ?, ?, ?)}", 
                  (name, email, phone, dob, year, user_id, dept_id, new_id_param))
  ```

#### `sp_get_student_by_id`
- **Purpose**: Retrieves full student details and their department name.
- **Input Parameters**:
  - `@StudentID` (INT)
- **Output Structure**: `student_id`, `name`, `email`, `phone`, `date_of_birth`, `enrollment_year`, `gpa`, `department_name`.
- **How to Call**:
  ```python
  cursor.execute("EXEC sp_get_student_by_id @StudentID = ?", student_id)
  row = cursor.fetchone()
  ```

#### `sp_update_student_contact`
- **Purpose**: Updates the email and phone number for a student.
- **Input Parameters**:
  - `@StudentID` (INT)
  - `@Email` (VARCHAR)
  - `@Phone` (VARCHAR)
- **Output / Returns**: None (Row count updated).
- **How to Call**:
  ```python
  cursor.execute("EXEC sp_update_student_contact @StudentID = ?, @Email = ?, @Phone = ?", 
                 student_id, new_email, new_phone)
  ```

#### `sp_deactivate_student_account`
- **Purpose**: Safely disables login access for the student instead of hard deleting records.
- **Input Parameters**:
  - `@StudentID` (INT)
- **Output / Returns**: None.
- **How to Call**:
  ```python
  cursor.execute("EXEC sp_deactivate_student_account @StudentID = ?", student_id)
  ```

---

### Enrollment Logic

#### `sp_enroll_student`
- **Purpose**: Enrolls a student in a course if they are not already enrolled.
- **Input Parameters**:
  - `@StudentID` (INT)
  - `@CourseID` (INT)
  - `@SemesterID` (INT)
- **Output / Returns**: `@NewEnrollID` (INT OUTPUT). Returns `-1` if already enrolled.
- **How to Call**:
  ```python
  cursor.execute("{CALL sp_enroll_student (?, ?, ?, ?)}", 
                  (student_id, course_id, semester_id, new_enroll_id_param))
  ```

#### `sp_process_final_grade`
- **Purpose**: Updates a student's score for an enrollment, updates status to 'completed', and automatically recalculates their overall GPA.
- **Input Parameters**:
  - `@EnrollID` (INT)
  - `@Score` (FLOAT)
  - `@GradeLetter` (VARCHAR)
- **Output / Returns**: None.
- **How to Call**:
  ```python
  cursor.execute("EXEC sp_process_final_grade @EnrollID = ?, @Score = ?, @GradeLetter = ?", 
                 enroll_id, score, grade_letter)
  ```

---

### Payment Processing

#### `sp_create_payment_request`
- **Purpose**: Creates a pending payment record for a student.
- **Input Parameters**:
  - `@StudentID` (INT)
  - `@SemesterID` (INT)
  - `@Amount` (FLOAT)
  - `@Description` (NVARCHAR)
- **Output / Returns**: `@NewPaymentID` (INT OUTPUT)
- **How to Call**:
  ```python
  cursor.execute("{CALL sp_create_payment_request (?, ?, ?, ?, ?)}", 
                  (student_id, semester_id, amount, description, new_payment_param))
  ```

#### `sp_process_payment`
- **Purpose**: Updates a payment status to paid with the method used.
- **Input Parameters**:
  - `@PaymentID` (INT)
  - `@PaymentMethod` (NVARCHAR) - e.g., 'Credit Card', 'Bank Transfer'
  - `@Status` (VARCHAR) - typically 'paid'
- **Output / Returns**: None.
- **How to Call**:
  ```python
  cursor.execute("EXEC sp_process_payment @PaymentID = ?, @PaymentMethod = ?, @Status = ?", 
                 payment_id, method, 'paid')
  ```

#### `sp_get_student_payments`
- **Purpose**: Retrieves all payments and statuses for a student.
- **Input Parameters**:
  - `@StudentID` (INT)
- **Output Structure**: `payment_id`, `semester_name`, `amount`, `status`, `payment_date`, `payment_method`.
- **How to Call**:
  ```python
  cursor.execute("EXEC sp_get_student_payments @StudentID = ?", student_id)
  rows = cursor.fetchall()
  ```

---

## 3. UI and View Queries (`ui_queries.sql`)

This script contains stored procedures specifically requested by the frontend/dashboard logic to run `SELECT` operations. By refactoring these out, the Backend remains clean and securely executes endpoints.

### Dashboard / Info Procedures
- `sp_get_active_semester`: Get the currently active semester info.
- `sp_verify_mfa_user_login`: Used during MFA verification to get the user ID and role matching an email.
- `sp_get_student_dashboard_summary`: Gets combined dashboard info for students (info, total credits, GPA).
- `sp_get_student_schedule`: Retrieves a student's course schedule.
- `sp_get_teacher_dashboard_stats`: Gets courses count and distinct students count for a teacher.
- `sp_get_available_courses_for_enrollment`: Checks which courses are available in a semester and counts current enrollment.
- `sp_get_teacher_academic_course`: Allows the teacher to fetch their latest active course ID and info.
- `sp_get_academic_course_students`: Gets the enrolled student list for grading and attendance scoring.
- `sp_get_admin_dashboard_stats`: Gets total system stats (students, teachers, courses, pending payments).

#### `sp_get_student_transcript`
- **Purpose**: Generates a full academic transcript for a student.
- **Input Parameters**:
  - `@StudentID` (INT)
- **Output Structure**: `course_name`, `credits`, `semester_name`, `enrolled_date`, `status`, `score`, `grade_letter`.
- **How to Call**:
  ```python
  cursor.execute("EXEC sp_get_student_transcript @StudentID = ?", student_id)
  ```

#### `sp_get_class_roster`
- **Purpose**: Gets a list of enrolled students for a specific course and semester.
- **Input Parameters**:
  - `@CourseID` (INT)
  - `@SemesterID` (INT)
- **Output Structure**: `enroll_id`, `student_id`, `student_name`, `department_name`, `status`, `enrolled_date`.
- **How to Call**:
  ```python
  cursor.execute("EXEC sp_get_class_roster @CourseID = ?, @SemesterID = ?", course_id, semester_id)
  ```

#### `sp_get_top_students`
- **Purpose**: Dashboard query to get top-performing students by GPA.
- **Input Parameters**:
  - `@Limit` (INT) - *Optional, defaults to 10*
- **Output Structure**: `student_id`, `name`, `department_name`, `gpa`.
- **How to Call**:
  ```python
  cursor.execute("EXEC sp_get_top_students @Limit = ?", limit)
  ```

---

## 4. Admin Management Procedures (`sp_admin_management.sql`)

### List/Retrieval Procedures

#### `sp_get_all_students`
- **Purpose**: Retrieves a comprehensive list of all students with profile details.
- **Input Parameters**: None
- **Output Structure**: `student_id`, `name`, `email`, `phone`, `date_of_birth`, `enrollment_year`, `gpa`, `department_name`, `is_active`.
- **How to Call**:
  ```python
  cursor.execute("EXEC sp_get_all_students")
  rows = cursor.fetchall()
  ```

#### `sp_get_all_teachers`
- **Purpose**: Retrieves a comprehensive list of all teachers with department info.
- **Input Parameters**: None
- **Output Structure**: `teacher_id`, `name`, `email`, `phone`, `department_name`, `is_active`.
- **How to Call**:
  ```python
  cursor.execute("EXEC sp_get_all_teachers")
  rows = cursor.fetchall()
  ```

#### `sp_get_all_courses`
- **Purpose**: Retrieves all courses with teacher, department, and enrollment count details.
- **Input Parameters**: None
- **Output Structure**: `course_id`, `course_name`, `credits`, `teacher_name`, `department_name`, `semester_name`, `enrolled_count`.
- **How to Call**:
  ```python
  cursor.execute("EXEC sp_get_all_courses")
  rows = cursor.fetchall()
  ```

#### `sp_get_all_payments`
- **Purpose**: Retrieves all payment records with student and semester details.
- **Input Parameters**: None
- **Output Structure**: `payment_id`, `student_name`, `email`, `semester_name`, `amount`, `status`, `payment_date`, `payment_method`, `created_at`.
- **How to Call**:
  ```python
  cursor.execute("EXEC sp_get_all_payments")
  rows = cursor.fetchall()
  ```

### Profile Procedures

#### `sp_get_student_profile`
- **Purpose**: Gets complete student profile for editing/viewing.
- **Input Parameters**:
  - `@StudentID` (INT)
- **Output Structure**: `student_id`, `name`, `email`, `phone`, `date_of_birth`, `enrollment_year`, `gpa`, `department_id`, `department_name`, `username`, `is_active`.
- **How to Call**:
  ```python
  cursor.execute("EXEC sp_get_student_profile @StudentID = ?", student_id)
  ```

#### `sp_get_teacher_profile`
- **Purpose**: Gets complete teacher profile for editing/viewing.
- **Input Parameters**:
  - `@TeacherID` (INT)
- **Output Structure**: `teacher_id`, `name`, `email`, `phone`, `department_id`, `department_name`, `username`, `is_active`.
- **How to Call**:
  ```python
  cursor.execute("EXEC sp_get_teacher_profile @TeacherID = ?", teacher_id)
  ```

### Update Procedures

#### `sp_update_student_department`
- **Purpose**: Admin updates a student's department assignment.
- **Input Parameters**:
  - `@StudentID` (INT)
  - `@DepartmentID` (INT)
- **Output / Returns**: None
- **How to Call**:
  ```python
  cursor.execute("EXEC sp_update_student_department @StudentID = ?, @DepartmentID = ?", student_id, dept_id)
  conn.commit()
  ```

#### `sp_update_teacher_info`
- **Purpose**: Updates teacher's contact information (email, phone).
- **Input Parameters**:
  - `@TeacherID` (INT)
  - `@Email` (VARCHAR)
  - `@Phone` (VARCHAR)
- **Output / Returns**: None
- **How to Call**:
  ```python
  cursor.execute("EXEC sp_update_teacher_info @TeacherID = ?, @Email = ?, @Phone = ?", teacher_id, email, phone)
  conn.commit()
  ```

### Dropdown/Lookup Procedures

#### `sp_get_all_departments`
- **Purpose**: Gets list of all departments for dropdown selection.
- **Input Parameters**: None
- **Output Structure**: `department_id`, `department_name`.
- **How to Call**:
  ```python
  cursor.execute("EXEC sp_get_all_departments")
  rows = cursor.fetchall()
  ```

#### `sp_get_all_semesters`
- **Purpose**: Gets list of all semesters for dropdown selection, ordered by most recent first.
- **Input Parameters**: None
- **Output Structure**: `semester_id`, `name`.
- **How to Call**:
  ```python
  cursor.execute("EXEC sp_get_all_semesters")
  rows = cursor.fetchall()
  ```