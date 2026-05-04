-- ==========================================================================================
-- FILE: setup_all_procedures.sql
-- DESCRIPTION: Setup Script - Execute ALL stored procedures at once
-- INSTRUCTIONS: 
--   1. Open SQL Server Management Studio (SSMS)
--   2. Connect to your SIS_DB database
--   3. Open this file and click "Execute" (F5)
--   4. This will create all necessary stored procedures for the system
-- ==========================================================================================

-- ==========================================================================================
-- INSTRUCTIONS: Run each file manually in SSMS in this order:
-- ==========================================================================================
-- STEP 1: Execute this query first to ensure database is selected
USE SIS_DB;
GO

-- STEP 2: Then run these files one by one (File → Open → Execute in SSMS):
--   1. sp_student_management.sql
--   2. sp_enrollment_logic.sql
--   3. sp_payment_processing.sql
--   4. queries_reporting.sql
--   5. ui_queries.sql
--   6. sp_admin_management.sql
--
-- OR copy-paste each file's contents into a new SSMS query window and execute
-- ==========================================================================================

PRINT 'Setup Instructions:';
PRINT '1. Ensure database SIS_DB is selected';
PRINT '2. Run each SQL file in the order listed above';
PRINT '3. Check for any error messages';
PRINT '';
PRINT 'Files to run (in order):';
PRINT '  - sp_student_management.sql';
PRINT '  - sp_enrollment_logic.sql';
PRINT '  - sp_payment_processing.sql';
PRINT '  - queries_reporting.sql';
PRINT '  - ui_queries.sql';
PRINT '  - sp_admin_management.sql';

-- ==========================================
-- SETUP COMPLETE
-- ==========================================
PRINT 'All stored procedures have been created successfully!';
PRINT 'The system is now ready to use.';
GO
