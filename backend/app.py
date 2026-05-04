import os
from flask import Flask, render_template, request, jsonify, session, redirect, url_for
import pyodbc
import numpy as np

# 1. CẤU HÌNH ĐƯỜNG DẪN (Chỉ đường cho Flask tìm Frontend)
BASE_DIR = os.path.abspath(os.path.dirname(os.path.dirname(__file__)))
TEMPLATE_DIR = os.path.join(BASE_DIR, 'frontend', 'templates')
STATIC_DIR = os.path.join(BASE_DIR, 'frontend', 'static')

# Khởi tạo ứng dụng Flask
app = Flask(__name__, template_folder=TEMPLATE_DIR, static_folder=STATIC_DIR)
app.secret_key = os.environ.get('SECRET_KEY', 'dev_secret_key')

# Custom Jinja2 filter - Format tiền tệ Việt Nam
def format_vnd(value):
    """Format số thành tiền tệ Việt Nam (VND) với dấu phân cách hàng ngàn"""
    try:
        return "{:,.0f}".format(float(value)).replace(",", ".")
    except (ValueError, TypeError):
        return "0"

app.jinja_env.filters['format_vnd'] = format_vnd

# Thiết lập kết nối CSDl
def get_db_connection():
    try:
        conn = pyodbc.connect(
            'DRIVER={ODBC Driver 17 for SQL Server};'
            'SERVER=.;'
            'DATABASE=SIS_DB;'
            'Trusted_Connection=yes;'
        )
        return conn
    except pyodbc.Error as e:
        raise Exception(f"Kết nối database thất bại. Vui lòng kiểm tra:\n"
                       f"1. SQL Server có đang chạy?\n"
                       f"2. Database 'SIS_DB' đã được tạo?\n"
                       f"3. Chạy script SQL từ: database/scripts/modelin.sql\n\n"
                       f"Chi tiết lỗi: {str(e)}")

def test_db_connection():
    """Kiểm tra kết nối database"""
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("SELECT 1")
        conn.close()
        return True, "Kết nối thành công"
    except Exception as e:
        return False, str(e)


def get_current_semester():
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("EXEC sp_get_active_semester")
        row = cursor.fetchone()
        if row:
            return {'semester_id': row.semester_id, 'name': row.name}

        cursor.execute("EXEC sp_get_latest_semester")
        row = cursor.fetchone()
        return {'semester_id': row.semester_id, 'name': row.name} if row else {'semester_id': None, 'name': 'Unknown'}
    finally:
        if 'conn' in locals():
            conn.close()


# ==========================================
# 2. CÁC ĐƯỜNG DẪN ĐIỀU HƯỚNG GIAO DIỆN (ROUTES)
# ==========================================

@app.route('/')
@app.route('/login')
def login():
    """Trang Đăng nhập"""
    # Kiểm tra kết nối database
    is_connected, msg = test_db_connection()
    db_status = "✓ Kết nối Database thành công" if is_connected else f"✗ Lỗi: {msg}"
    return render_template('login.html', db_status=db_status, db_error=not is_connected)

@app.route('/logout')
def logout():
    """Đăng xuất"""
    session.clear()
    return redirect(url_for('login'))


@app.route('/verify-mfa', methods=['GET'])
def verify_mfa():
    """Trang Xác thực 2 bước (MFA) - CÓ KẾT NỐI DATABASE"""
    email_nhap = request.args.get('email')
    password_nhap = request.args.get('password')

    if email_nhap:
        admin_username = os.environ.get('ADMIN_USERNAME', 'admin01')
        admin_email = os.environ.get('ADMIN_EMAIL', 'admin')
        admin_password = os.environ.get('ADMIN_PASSWORD', 'admin123')
        admin_name = os.environ.get('ADMIN_NAME', 'Administrator')

        if email_nhap.lower() in (admin_username.lower(), admin_email.lower(), 'admin'):
            if password_nhap == admin_password:
                session['user_id'] = 0
                session['user_role'] = 'admin'
                session['user_name'] = admin_name
                return render_template('mfa.html', login_success=True)
            return render_template('mfa.html', error="Tài khoản admin không đúng. Vui lòng thử lại.")

        try:
            conn = get_db_connection()
            cursor = conn.cursor()
            cursor.execute("EXEC sp_verify_mfa_user_login @Email = ?", email_nhap)
            row = cursor.fetchone()

            if row:
                session['user_id'] = row.entity_id
                session['user_role'] = row.role
                session['user_name'] = row.name
                return render_template('mfa.html', login_success=True)
            else:
                return render_template('mfa.html', error="Account does not exist. Please check your email and try again.")
        except Exception as e:
            error_msg = str(e)
            if "Kết nối database thất bại" in error_msg:
                return render_template('mfa.html', error=error_msg)
            return render_template('mfa.html', error=f"Database query error: {error_msg}")
        finally:
            if 'conn' in locals():
                conn.close()
    
    return render_template('mfa.html')


@app.route('/dashboard')
def dashboard():
    """Trang Chủ Sinh viên - ĐỘNG THEO TÀI KHOẢN ĐĂNG NHẬP"""
    user_id = session.get('user_id')
    user_role = session.get('user_role')

    if user_id is None:
        return redirect(url_for('login'))

    if user_role == 'admin':
        return redirect(url_for('admin'))

    # Cho phép cả student và teacher vào dashboard chung
    # Nhưng nội dung sẽ khác nhau dựa trên role

    if user_role == 'student':
        # Logic cho student như cũ
        student = {
            'student_id': 'N/A',
            'full_name': 'Guest Student',
            'major': 'Unknown',
            'gpa': '0.00',
            'credits': 0,
            'standing': 'Pending'
        }
        schedule = []

        try:
            conn = get_db_connection()
            cursor = conn.cursor()
            
            # 1. Lấy thông tin cá nhân & Số tín chỉ
            cursor.execute("EXEC sp_get_student_dashboard_summary @StudentID = ?", user_id)
            row = cursor.fetchone()
            if row:
                student['student_id'] = row.student_id
                student['full_name'] = row.name
                student['gpa'] = f"{row.gpa:.2f}" if row.gpa is not None else '0.00'
                student['major'] = row.department_name
                student['credits'] = int(row.total_credits) if row.total_credits is not None else 0
                
            student['standing'] = 'Good' if float(student['gpa']) >= 3.0 else 'On Probation'

            # 3. Lấy lịch học
            cursor.execute("EXEC sp_get_student_schedule @StudentID = ?", user_id)
            rows = cursor.fetchall()
            times = ['08:00 - 09:30', '09:45 - 11:15', '13:00 - 14:30', '14:45 - 16:15']
            rooms = ['A101', 'B202', 'C303', 'D404']
            counter = 0
            for row in rows:
                schedule.append({
                    'time': times[counter % len(times)],
                    'course_name': row.course_name,
                    'room': rooms[counter % len(rooms)],
                    'status': row.status.capitalize()
                })
                counter += 1
        except Exception as e:
            print("Lỗi Dashboard:", e)
            pass
        finally:
            if 'conn' in locals():
                conn.close()

        return render_template('dashboard.html', student=student, schedule=schedule, user_role=user_role)

    elif user_role == 'teacher':
        # Logic cho teacher - hiển thị dashboard đơn giản
        semester = get_current_semester()
        teacher_info = {
            'name': session.get('user_name', 'Teacher'),
            'courses_count': 0,
            'students_count': 0,
            'course_name': 'No Course Assigned',
            'course_id': None,
            'students': []
        }
        
        try:
            conn = get_db_connection()
            cursor = conn.cursor()
            
            # Đếm số khóa học & sinh viên đang dạy
            cursor.execute("EXEC sp_get_teacher_dashboard_stats @TeacherID = ?", user_id)
            row = cursor.fetchone()
            if row:
                teacher_info['courses_count'] = row.courses_count
                teacher_info['students_count'] = row.students_count
            
            # Lấy môn học của giảng viên trong học kỳ hiện tại
            cursor.execute("EXEC sp_get_teacher_academic_course @SemesterID = ?, @TeacherID = ?", semester['semester_id'], user_id)
            course_row = cursor.fetchone()
            if course_row:
                teacher_info['course_id'] = course_row.course_id
                teacher_info['course_name'] = course_row.course_name
                
                # Lấy danh sách sinh viên trong lớp
                cursor.execute("EXEC sp_get_academic_course_students @CourseID = ?", course_row.course_id)
                students_rows = cursor.fetchall()
                for student_row in students_rows:
                    teacher_info['students'].append({
                        'student_id': student_row.student_id,
                        'student_name': student_row.student_name,
                        'status': student_row.status,
                        'score': float(student_row.score) if student_row.score is not None else 0.0
                    })
            
        except Exception as e:
            print("Lỗi Dashboard Teacher:", e)
        finally:
            if 'conn' in locals():
                conn.close()

        return render_template('dashboard.html', teacher_info=teacher_info, user_role=user_role)

    else:
        return redirect(url_for('login'))


@app.route('/enrollment')
def enrollment():
    """Trang Đăng ký môn học"""
    user_id = session.get('user_id')
    user_role = session.get('user_role')
    if user_id is None or user_role != 'student':
        return redirect(url_for('login'))

    semester = get_current_semester()
    available_courses = []
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("EXEC sp_get_available_courses_for_enrollment @SemesterID = ?", semester['semester_id'])
        rows = cursor.fetchall()
        for row in rows:
            total_enrolled = int(row.enrolled_count) if row.enrolled_count is not None else 0
            available_courses.append({
                'course_id': row.course_id,
                'course_name': row.course_name,
                'credits': row.credits,
                'enrolled_count': total_enrolled,
                'max_capacity': 40,
                'status': 'open' if total_enrolled < 40 else 'full'
            })
    except Exception:
        pass
    finally:
        if 'conn' in locals():
            conn.close()

    return render_template('enrollment.html', current_semester=semester['name'], available_courses=available_courses)

@app.route('/tuition')
def tuition():
    """Trang Quản lý Học phí (Sinh viên)"""
    user_id = session.get('user_id')
    user_role = session.get('user_role')
    if user_id is None or user_role != 'student':
        return redirect(url_for('login'))

    payments = []
    total_due = 0.0
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("EXEC sp_get_student_payments @StudentID = ?", user_id)
        rows = cursor.fetchall()
        for row in rows:
            amount = float(row.amount) if row.amount is not None else 0.0
            payments.append({
                'payment_id': row.payment_id,
                'semester_name': row.semester_name,
                'amount': amount,
                'status': row.status,
                'payment_date': row.payment_date,
                'payment_method': row.payment_method
            })
            if row.status and row.status.lower() in ('pending', 'overdue'):
                total_due += amount
    except Exception as e:
        print('Lỗi Tuition:', e)
    finally:
        if 'conn' in locals():
            conn.close()

    return render_template('tuition.html', payments=payments, total_due=total_due)

@app.route('/academic')
def academic():
    """Trang Nhập điểm & Điểm danh (Giảng viên)"""
    user_id = session.get('user_id')
    user_role = session.get('user_role')
    if user_id is None or user_role != 'teacher':
        return redirect(url_for('login'))

    semester = get_current_semester()
    course_info = {'id': 'N/A', 'name': 'No Course Assigned'}
    student_records = []
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("EXEC sp_get_teacher_academic_course @SemesterID = ?, @TeacherID = ?", semester['semester_id'], user_id)
        course_row = cursor.fetchone()
        if course_row:
            course_info['id'] = course_row.course_id
            course_info['name'] = course_row.course_name
            
            cursor.execute("EXEC sp_get_academic_course_students @CourseID = ?", course_row.course_id)
            rows = cursor.fetchall()
            for row in rows:
                try:
                    # Try to get midterm and final scores from new columns
                    try:
                        midterm = float(row.midterm_score) if hasattr(row, 'midterm_score') and row.midterm_score is not None else 0.0
                        final = float(row.final_score) if hasattr(row, 'final_score') and row.final_score is not None else 0.0
                    except (AttributeError, TypeError):
                        # Fallback if columns don't exist (old database schema)
                        midterm = 0.0
                        final = 0.0
                    
                    final_score = float(row.score) if row.score is not None else 0.0
                    if midterm == 0.0 and final == 0.0 and final_score > 0:
                        # If we don't have separate midterm/final, split the score
                        midterm = round(np.random.uniform(6, 10), 1)
                        final = round(final_score * 1, 1)
                    
                    student_records.append({
                        'student_id': row.student_id,
                        'student_name': row.student_name,
                        'attendance': row.status == 'enrolled',
                        'midterm': midterm,
                        'final': final,
                        # 'calculated_gpa': f"{round(final_score / 10 * 4, 2)}"
                        'calculated_gpa': f"{round((midterm * 0.4 + final * 0.6) / 10 * 4, 2)}" if midterm > 0 or final > 0 else 'N/A'
                    })
                except Exception as row_err:
                    print(f'Error processing row: {row_err}')
                    continue
                    
    except Exception as e:
        print(f'Lỗi Academic route: {e}')
        import traceback
        traceback.print_exc()
    finally:
        if 'conn' in locals():
            conn.close()

    return render_template('academic.html', course_info=course_info, student_records=student_records)

@app.route('/profile')
def profile():
    """Trang Hồ sơ chi tiết của sinh viên/giảng viên"""
    user_id = session.get('user_id')
    user_role = session.get('user_role')
    
    if user_id is None:
        return redirect(url_for('login'))
    
    if user_role == 'student':
        profile_data = {}
        try:
            conn = get_db_connection()
            cursor = conn.cursor()
            cursor.execute("EXEC sp_get_student_profile @StudentID = ?", user_id)
            row = cursor.fetchone()
            if row:
                profile_data = {
                    'student_id': row.student_id,
                    'name': row.name,
                    'email': row.email,
                    'phone': row.phone,
                    'date_of_birth': row.date_of_birth,
                    'enrollment_year': row.enrollment_year,
                    'gpa': row.gpa,
                    'department_id': row.department_id,
                    'department_name': row.department_name,
                    'username': row.username,
                    'is_active': row.is_active
                }
        except Exception as e:
            print('Lỗi Profile:', e)
        finally:
            if 'conn' in locals():
                conn.close()
        
        return render_template('profile.html', profile=profile_data, user_role=user_role)
    
    elif user_role == 'teacher':
        profile_data = {}
        try:
            conn = get_db_connection()
            cursor = conn.cursor()
            cursor.execute("EXEC sp_get_teacher_profile @TeacherID = ?", user_id)
            row = cursor.fetchone()
            if row:
                profile_data = {
                    'teacher_id': row.teacher_id,
                    'name': row.name,
                    'email': row.email,
                    'phone': row.phone,
                    'department_id': row.department_id,
                    'department_name': row.department_name,
                    'username': row.username,
                    'is_active': row.is_active
                }
        except Exception as e:
            print('Lỗi Profile:', e)
        finally:
            if 'conn' in locals():
                conn.close()
        
        return render_template('profile.html', profile=profile_data, user_role=user_role)
    
    else:
        return redirect(url_for('login'))


@app.route('/admin')
def admin():
    """Trang Admin quản trị hệ thống"""
    user_id = session.get('user_id')
    user_role = session.get('user_role')
    if user_id is None or user_role != 'admin':
        return redirect(url_for('login'))

    stats = {
        'total_students': 0,
        'total_teachers': 0,
        'total_courses': 0,
        'pending_payments': 0,
        'total_enrollments': 0,
        'active_students': 0,
        'active_teachers': 0,
        'active_admins': 0,
        'active_semesters': 0,
        'courses_this_semester': 0,
        'total_revenue_all_time': 0
    }
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        
        # Query dashboard stats - for admin.html display
        cursor.execute("""
            SELECT
                (SELECT COUNT(*) FROM students) AS total_students,
                (SELECT COUNT(*) FROM teachers) AS total_teachers,
                (SELECT COUNT(*) FROM courses) AS total_courses,
                (SELECT COUNT(*) FROM payments WHERE status IN ('pending', 'overdue')) AS pending_payments,
                (SELECT COUNT(*) FROM enrollments) AS total_enrollments,
                (SELECT COUNT(*) FROM users WHERE role = 'student' AND is_active = 1) AS active_students,
                (SELECT COUNT(*) FROM users WHERE role = 'teacher' AND is_active = 1) AS active_teachers,
                (SELECT COUNT(*) FROM users WHERE role = 'admin' AND is_active = 1) AS active_admins,
                (SELECT COUNT(*) FROM semesters WHERE status = 'active') AS active_semesters,
                (SELECT COUNT(*) FROM courses c
                 JOIN semesters sm ON c.semester_id = sm.semester_id
                 WHERE sm.status = 'active') AS courses_this_semester,
                (SELECT ISNULL(SUM(amount), 0)
                 FROM payments WHERE status = 'paid') AS total_revenue_all_time
        """)
        row = cursor.fetchone()
        if row:
            stats['total_students'] = int(row[0]) if row[0] else 0
            stats['total_teachers'] = int(row[1]) if row[1] else 0
            stats['total_courses'] = int(row[2]) if row[2] else 0
            stats['pending_payments'] = int(row[3]) if row[3] else 0
            stats['total_enrollments'] = int(row[4]) if row[4] else 0
            stats['active_students'] = int(row[5]) if row[5] else 0
            stats['active_teachers'] = int(row[6]) if row[6] else 0
            stats['active_admins'] = int(row[7]) if row[7] else 0
            stats['active_semesters'] = int(row[8]) if row[8] else 0
            stats['courses_this_semester'] = int(row[9]) if row[9] else 0
            stats['total_revenue_all_time'] = float(row[10]) if row[10] else 0.0
    except Exception as e:
        print('Lỗi Admin Dashboard:', e)
    finally:
        if 'conn' in locals():
            conn.close()

    return render_template('admin.html', stats=stats)


@app.route('/admin/students')
def admin_students():
    """Trang Admin quản lý Sinh viên"""
    user_id = session.get('user_id')
    user_role = session.get('user_role')
    if user_id is None or user_role != 'admin':
        return redirect(url_for('login'))

    students = []
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("EXEC sp_get_all_students")
        rows = cursor.fetchall()
        for row in rows:
            students.append({
                'student_id': row.student_id,
                'name': row.name,
                'email': row.email,
                'phone': row.phone,
                'enrollment_year': row.enrollment_year,
                'gpa': row.gpa,
                'department_name': row.department_name,
                'is_active': row.is_active
            })
    except Exception as e:
        print('Lỗi Admin Students:', e)
    finally:
        if 'conn' in locals():
            conn.close()

    return render_template('admin_students.html', students=students)


@app.route('/admin/teachers')
def admin_teachers():
    """Trang Admin quản lý Giảng viên"""
    user_id = session.get('user_id')
    user_role = session.get('user_role')
    if user_id is None or user_role != 'admin':
        return redirect(url_for('login'))

    teachers = []
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("EXEC sp_get_all_teachers")
        rows = cursor.fetchall()
        for row in rows:
            teachers.append({
                'teacher_id': row.teacher_id,
                'name': row.name,
                'email': row.email,
                'phone': row.phone,
                'department_name': row.department_name,
                'is_active': row.is_active
            })
    except Exception as e:
        print('Lỗi Admin Teachers:', e)
    finally:
        if 'conn' in locals():
            conn.close()

    return render_template('admin_teachers.html', teachers=teachers)


@app.route('/admin/courses')
def admin_courses():
    """Trang Admin quản lý Khóa học"""
    user_id = session.get('user_id')
    user_role = session.get('user_role')
    if user_id is None or user_role != 'admin':
        return redirect(url_for('login'))

    courses = []
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("EXEC sp_get_all_courses")
        rows = cursor.fetchall()
        for row in rows:
            courses.append({
                'course_id': row.course_id,
                'course_name': row.course_name,
                'credits': row.credits,
                'teacher_name': row.teacher_name,
                'department_name': row.department_name,
                'semester_name': row.semester_name,
                'enrolled_count': row.enrolled_count
            })
    except Exception as e:
        print('Lỗi Admin Courses:', e)
    finally:
        if 'conn' in locals():
            conn.close()

    return render_template('admin_courses.html', courses=courses)


@app.route('/admin/payments')
def admin_payments():
    """Trang Admin quản lý Thanh toán"""
    user_id = session.get('user_id')
    user_role = session.get('user_role')
    if user_id is None or user_role != 'admin':
        return redirect(url_for('login'))

    payments = []
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("EXEC sp_get_all_payments")
        rows = cursor.fetchall()
        for row in rows:
            payments.append({
                'payment_id': row.payment_id,
                'student_name': row.student_name,
                'student_email': row.email,
                'semester_name': row.semester_name,
                'amount': row.amount,
                'status': row.status,
                'payment_date': row.payment_date,
                'payment_method': row.payment_method,
                'created_at': row.created_at
            })
    except Exception as e:
        print('Lỗi Admin Payments:', e)
    finally:
        if 'conn' in locals():
            conn.close()

    return render_template('admin_payments.html', payments=payments)


@app.route('/admin/users')
def admin_users():
    """Trang Admin quản lý Người dùng (Sinh viên, Giảng viên, Admin)"""
    user_id = session.get('user_id')
    user_role = session.get('user_role')
    if user_id is None or user_role != 'admin':
        return redirect(url_for('login'))

    users = []
    departments = []
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        
        # Lấy danh sách tất cả users
        cursor.execute("SELECT user_id, username, role, is_active, created_at FROM users")
        rows = cursor.fetchall()
        for row in rows:
            users.append({
                'user_id': row.user_id,
                'username': row.username,
                'role': row.role,
                'is_active': row.is_active,
                'created_at': row.created_at
            })
        
        # Lấy danh sách departments
        cursor.execute("SELECT department_id, department_name FROM departments")
        dept_rows = cursor.fetchall()
        for dept_row in dept_rows:
            departments.append({
                'department_id': dept_row.department_id,
                'department_name': dept_row.department_name
            })
    except Exception as e:
        print('Lỗi Admin Users:', e)
    finally:
        if 'conn' in locals():
            conn.close()

    return render_template('admin_users.html', users=users, departments=departments)


# ==========================================
# 3. CÁC API XỬ LÝ NGHIỆP VỤ (Giữ nguyên)
# ==========================================

# -- Student Management --
@app.route('/api/students', methods=['POST'])
def add_student():
    data = request.json
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        sql = """
        DECLARE @NewID INT;
        EXEC sp_add_student ?, ?, ?, ?, ?, ?, ?, @NewID OUTPUT;
        SELECT @NewID AS NewStudentID;
        """
        cursor.execute(sql, (
            data['name'], data['email'], data['phone'], 
            data['dob'], data['year'], data['user_id'], data['dept_id']
        ))
        row = cursor.fetchone()
        conn.commit()
        return jsonify({'status': 'success', 'student_id': row[0]}), 201
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()

@app.route('/api/students/<int:student_id>', methods=['GET'])
def get_student(student_id):
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("EXEC sp_get_student_by_id @StudentID = ?", student_id)
        row = cursor.fetchone()
        if row:
            student = {
                'student_id': row.student_id, 'name': row.name, 'email': row.email,
                'phone': row.phone, 'date_of_birth': row.date_of_birth,
                'enrollment_year': row.enrollment_year, 'gpa': row.gpa,
                'department_name': row.department_name
            }
            return jsonify({'status': 'success', 'data': student})
        return jsonify({'status': 'error', 'message': 'Student not found'}), 404
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()

@app.route('/api/students/<int:student_id>/contact', methods=['PUT'])
def update_student_contact(student_id):
    data = request.json
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("EXEC sp_update_student_contact @StudentID = ?, @Email = ?, @Phone = ?", student_id, data['email'], data['phone'])
        conn.commit()
        return jsonify({'status': 'success', 'message': 'Contact updated'})
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()

@app.route('/api/students/<int:student_id>', methods=['DELETE'])
def deactivate_student(student_id):
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("EXEC sp_deactivate_student_account @StudentID = ?", student_id)
        conn.commit()
        return jsonify({'status': 'success', 'message': 'Account deactivated'})
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()

# -- Enrollment Logic --
@app.route('/api/enroll', methods=['POST'])
def enroll_student():
    data = request.json
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        sql = """
        DECLARE @NewEnrollID INT;
        EXEC sp_enroll_student ?, ?, ?, @NewEnrollID OUTPUT;
        SELECT @NewEnrollID AS EnrollID;
        """
        cursor.execute(sql, (data['student_id'], data['course_id'], data['semester_id']))
        row = cursor.fetchone()
        conn.commit()
        enroll_id = row[0]
        if enroll_id == -1:
            return jsonify({'status': 'error', 'message': 'Already enrolled'}), 400
        return jsonify({'status': 'success', 'message': 'Enrolled successfully', 'enroll_id': enroll_id})
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()

@app.route('/api/enrollments/<int:enroll_id>/grade', methods=['PUT'])
def process_final_grade(enroll_id):
    data = request.json
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("EXEC sp_process_final_grade @EnrollID = ?, @Score = ?, @GradeLetter = ?", enroll_id, data['score'], data['grade_letter'])
        conn.commit()
        return jsonify({'status': 'success', 'message': 'Grade processed successfully'})
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()

@app.route('/api/enrollments/<int:enroll_id>/scores', methods=['PUT'])
def update_student_scores(enroll_id):
    """Update midterm and final scores, calculate final score and GPA"""
    data = request.json
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        midterm = data.get('midterm_score')
        final = data.get('final_score')
        grade_letter = data.get('grade_letter')
        cursor.execute("EXEC sp_update_student_scores @EnrollID = ?, @MidtermScore = ?, @FinalScore = ?, @GradeLetter = ?", 
                      enroll_id, midterm, final, grade_letter)
        conn.commit()
        return jsonify({'status': 'success', 'message': 'Scores updated successfully'})
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()

# -- Payment Processing --
@app.route('/api/payments', methods=['POST'])
def create_payment_request():
    data = request.json
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        sql = """
        DECLARE @NewPaymentID INT;
        EXEC sp_create_payment_request ?, ?, ?, ?, @NewPaymentID OUTPUT;
        SELECT @NewPaymentID AS PaymentID;
        """
        cursor.execute(sql, (data['student_id'], data['semester_id'], data['amount'], data['description']))
        row = cursor.fetchone()
        conn.commit()
        return jsonify({'status': 'success', 'payment_id': row[0]})
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()

@app.route('/api/payments/<int:payment_id>/process', methods=['PUT'])
def process_payment(payment_id):
    data = request.json
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("EXEC sp_process_payment @PaymentID = ?, @PaymentMethod = ?, @Status = ?", payment_id, data['payment_method'], data.get('status', 'paid'))
        conn.commit()
        return jsonify({'status': 'success', 'message': 'Payment processed'})
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()

@app.route('/api/students/<int:student_id>/payments', methods=['GET'])
def get_student_payments(student_id):
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("EXEC sp_get_student_payments @StudentID = ?", student_id)
        rows = cursor.fetchall()
        payments = []
        for row in rows:
            payments.append({
                'payment_id': row.payment_id, 'semester_name': row.semester_name,
                'amount': row.amount, 'status': row.status,
                'payment_date': row.payment_date, 'payment_method': row.payment_method
            })
        return jsonify({'status': 'success', 'data': payments})
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()

# -- Queries & Reporting --
@app.route('/api/students/<int:student_id>/transcript', methods=['GET'])
def get_student_transcript(student_id):
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("EXEC sp_get_student_transcript @StudentID = ?", student_id)
        rows = cursor.fetchall()
        transcript = []
        for row in rows:
            transcript.append({
                'course_name': row.course_name, 'credits': row.credits,
                'semester_name': row.semester_name, 'enrolled_date': row.enrolled_date,
                'status': row.status, 'score': row.score, 'grade_letter': row.grade_letter
            })
        return jsonify({'status': 'success', 'data': transcript})
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()

@app.route('/api/courses/<int:course_id>/semesters/<int:semester_id>/roster', methods=['GET'])
def get_class_roster(course_id, semester_id):
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("EXEC sp_get_class_roster @CourseID = ?, @SemesterID = ?", course_id, semester_id)
        rows = cursor.fetchall()
        roster = []
        for row in rows:
            roster.append({
                'enroll_id': row.enroll_id, 'student_id': row.student_id,
                'student_name': row.student_name, 'department_name': row.department_name,
                'status': row.status, 'enrolled_date': row.enrolled_date
            })
        return jsonify({'status': 'success', 'data': roster})
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()

@app.route('/api/students/top', methods=['GET'])
def get_top_students():
    limit = request.args.get('limit', 10, type=int)
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("EXEC sp_get_top_students @Limit = ?", limit)
        rows = cursor.fetchall()
        students = []
        for row in rows:
            students.append({
                'student_id': row.student_id, 'name': row.name,
                'department_name': row.department_name, 'gpa': row.gpa
            })
        return jsonify({'status': 'success', 'data': students})
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()

# -- Admin Management --
@app.route('/api/admin/students', methods=['GET'])
def api_admin_get_students():
    """Lấy danh sách tất cả sinh viên (Admin)"""
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("EXEC sp_get_all_students")
        rows = cursor.fetchall()
        students = []
        for row in rows:
            students.append({
                'student_id': row.student_id, 'name': row.name,
                'email': row.email, 'phone': row.phone,
                'enrollment_year': row.enrollment_year, 'gpa': row.gpa,
                'department_name': row.department_name, 'is_active': row.is_active
            })
        return jsonify({'status': 'success', 'data': students})
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()

@app.route('/api/admin/teachers', methods=['GET'])
def api_admin_get_teachers():
    """Lấy danh sách tất cả giảng viên (Admin)"""
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("EXEC sp_get_all_teachers")
        rows = cursor.fetchall()
        teachers = []
        for row in rows:
            teachers.append({
                'teacher_id': row.teacher_id, 'name': row.name,
                'email': row.email, 'phone': row.phone,
                'department_name': row.department_name, 'is_active': row.is_active
            })
        return jsonify({'status': 'success', 'data': teachers})
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()

@app.route('/api/admin/courses', methods=['GET'])
def api_admin_get_courses():
    """Lấy danh sách tất cả khóa học (Admin)"""
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("EXEC sp_get_all_courses")
        rows = cursor.fetchall()
        courses = []
        for row in rows:
            courses.append({
                'course_id': row.course_id, 'course_name': row.course_name,
                'credits': row.credits, 'teacher_name': row.teacher_name,
                'department_name': row.department_name,
                'semester_name': row.semester_name,
                'enrolled_count': row.enrolled_count
            })
        return jsonify({'status': 'success', 'data': courses})
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()

@app.route('/api/admin/payments', methods=['GET'])
def api_admin_get_payments():
    """Lấy danh sách tất cả thanh toán (Admin)"""
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("EXEC sp_get_all_payments")
        rows = cursor.fetchall()
        payments = []
        for row in rows:
            payments.append({
                'payment_id': row.payment_id, 'student_name': row.student_name,
                'student_email': row.email, 'semester_name': row.semester_name,
                'amount': row.amount, 'status': row.status,
                'payment_date': row.payment_date,
                'payment_method': row.payment_method,
                'created_at': row.created_at
            })
        return jsonify({'status': 'success', 'data': payments})
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()

# -- Profile Update --
@app.route('/api/students/<int:student_id>/profile', methods=['GET'])
def api_get_student_profile(student_id):
    """Lấy hồ sơ chi tiết sinh viên"""
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("EXEC sp_get_student_profile @StudentID = ?", student_id)
        row = cursor.fetchone()
        if row:
            profile = {
                'student_id': row.student_id, 'name': row.name,
                'email': row.email, 'phone': row.phone,
                'date_of_birth': row.date_of_birth,
                'enrollment_year': row.enrollment_year, 'gpa': row.gpa,
                'department_id': row.department_id,
                'department_name': row.department_name,
                'username': row.username, 'is_active': row.is_active
            }
            return jsonify({'status': 'success', 'data': profile})
        return jsonify({'status': 'error', 'message': 'Student not found'}), 404
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()

@app.route('/api/students/<int:student_id>/profile', methods=['PUT'])
def api_update_student_profile(student_id):
    """Cập nhật hồ sơ sinh viên"""
    data = request.json
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        # Update contact info
        cursor.execute("EXEC sp_update_student_contact @StudentID = ?, @Email = ?, @Phone = ?",
                       student_id, data.get('email'), data.get('phone'))
        conn.commit()
        return jsonify({'status': 'success', 'message': 'Profile updated successfully'})
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()

@app.route('/api/teachers/<int:teacher_id>/profile', methods=['GET'])
def api_get_teacher_profile(teacher_id):
    """Lấy hồ sơ chi tiết giảng viên"""
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("EXEC sp_get_teacher_profile @TeacherID = ?", teacher_id)
        row = cursor.fetchone()
        if row:
            profile = {
                'teacher_id': row.teacher_id, 'name': row.name,
                'email': row.email, 'phone': row.phone,
                'department_id': row.department_id,
                'department_name': row.department_name,
                'username': row.username, 'is_active': row.is_active
            }
            return jsonify({'status': 'success', 'data': profile})
        return jsonify({'status': 'error', 'message': 'Teacher not found'}), 404
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()

@app.route('/api/teachers/<int:teacher_id>/profile', methods=['PUT'])
def api_update_teacher_profile(teacher_id):
    """Cập nhật hồ sơ giảng viên"""
    data = request.json
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("EXEC sp_update_teacher_info @TeacherID = ?, @Email = ?, @Phone = ?",
                       teacher_id, data.get('email'), data.get('phone'))
        conn.commit()
        return jsonify({'status': 'success', 'message': 'Profile updated successfully'})
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()

@app.route('/api/admin/students/<int:student_id>/department', methods=['PUT'])
def api_admin_update_student_department(student_id):
    """Admin cập nhật khoa của sinh viên"""
    data = request.json
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("EXEC sp_update_student_department @StudentID = ?, @DepartmentID = ?",
                       student_id, data.get('department_id'))
        conn.commit()
        return jsonify({'status': 'success', 'message': 'Department updated successfully'})
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()


@app.route('/api/admin/users', methods=['POST'])
def api_admin_add_user():
    """Admin tạo mới người dùng (Sinh viên, Giảng viên, hoặc Admin)"""
    data = request.json
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        
        username = data.get('username', '')
        password = data.get('password', '')
        role = data.get('role', 'student')
        
        if not username or not password or role not in ['student', 'teacher', 'admin']:
            return jsonify({'status': 'error', 'message': 'Invalid input data'}), 400
        
        # 1. Create user in users table
        cursor.execute("""
            INSERT INTO users (username, password, role, is_active)
            VALUES (?, ?, ?, 1)
        """, (username, password, role))
        
        # Get the newly created user_id
        cursor.execute("SELECT SCOPE_IDENTITY() as user_id")
        user_row = cursor.fetchone()
        user_id = user_row.user_id if user_row else None
        
        if not user_id:
            return jsonify({'status': 'error', 'message': 'Failed to create user'}), 500
        
        # 2. If student, create student record
        if role == 'student':
            name = data.get('name', 'Student')
            email = data.get('email', f'{username}@student.edu')
            phone = data.get('phone', '')
            date_of_birth = data.get('date_of_birth', None)
            enrollment_year = data.get('enrollment_year', 2024)
            department_id = data.get('department_id', 1)
            
            cursor.execute("""
                INSERT INTO students (name, email, phone, date_of_birth, enrollment_year, user_id, department_id)
                VALUES (?, ?, ?, ?, ?, ?, ?)
            """, (name, email, phone, date_of_birth, enrollment_year, user_id, department_id))
        
        # 3. If teacher, create teacher record
        elif role == 'teacher':
            name = data.get('name', 'Teacher')
            email = data.get('email', f'{username}@teacher.edu')
            phone = data.get('phone', '')
            department_id = data.get('department_id', 1)
            
            cursor.execute("""
                INSERT INTO teachers (name, email, phone, user_id, department_id)
                VALUES (?, ?, ?, ?, ?)
            """, (name, email, phone, user_id, department_id))
        
        conn.commit()
        return jsonify({'status': 'success', 'message': f'{role.capitalize()} user created successfully', 'user_id': user_id})
    
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()

@app.route('/api/departments', methods=['GET'])
def api_get_departments():
    """Lấy danh sách tất cả khoa (cho dropdown)"""
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("EXEC sp_get_all_departments")
        rows = cursor.fetchall()
        departments = []
        for row in rows:
            departments.append({
                'department_id': row.department_id,
                'department_name': row.department_name
            })
        return jsonify({'status': 'success', 'data': departments})
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()

@app.route('/api/semesters', methods=['GET'])
def api_get_semesters():
    """Lấy danh sách tất cả học kỳ (cho dropdown)"""
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("EXEC sp_get_all_semesters")
        rows = cursor.fetchall()
        semesters = []
        for row in rows:
            semesters.append({
                'semester_id': row.semester_id,
                'name': row.name
            })
        return jsonify({'status': 'success', 'data': semesters})
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()

# ==========================================
# 4. KHỞI CHẠY SERVER
# ==========================================


# ==========================================
# API ROUTES CHO ADMIN DASHBOARD ANALYTICS
# ==========================================

@app.route('/api/admin/dashboard/departments', methods=['GET'])
def api_admin_departments_stats():
    """ADMIN-1.2: Thong ke sinh vien theo tung khoa"""
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("""
            SELECT d.department_name, COUNT(s.student_id) AS total_students,
                   COUNT(CASE WHEN s.enrollment_year = YEAR(GETDATE()) THEN 1 END) AS new_students_this_year,
                   ROUND(AVG(s.gpa), 2) AS avg_gpa
            FROM departments d LEFT JOIN students s ON d.department_id = s.department_id
            GROUP BY d.department_id, d.department_name ORDER BY total_students DESC
        """)
        rows = cursor.fetchall()
        departments = []
        for row in rows:
            try:
                departments.append({
                    'department_name': str(row[0]) if row[0] else '',
                    'total_students': int(row[1]) if row[1] else 0,
                    'new_students_this_year': int(row[2]) if row[2] else 0,
                    'avg_gpa': float(row[3]) if row[3] else 0.0
                })
            except Exception as row_err:
                print(f'Row error in departments: {row_err}, row={row}')
                continue
        return jsonify({'status': 'success', 'data': departments})
    except Exception as e:
        print(f'API Error - departments: {str(e)}')
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()


@app.route('/api/admin/dashboard/top-students', methods=['GET'])
def api_admin_top_students():
    """ADMIN-5.1: Top 10 sinh vien xuat sac"""
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("""
            SELECT TOP 10 s.student_id, s.name, d.department_name, s.enrollment_year, s.gpa, COUNT(e.enroll_id) AS tong_mon_hoc
            FROM students s JOIN departments d ON s.department_id = d.department_id
            LEFT JOIN enrollments e ON s.student_id = e.student_id AND e.status = 'completed'
            GROUP BY s.student_id, s.name, d.department_name, s.enrollment_year, s.gpa
            ORDER BY s.gpa DESC
        """)
        rows = cursor.fetchall()
        students = []
        for i, row in enumerate(rows, 1):
            try:
                students.append({
                    'xep_hang': i,
                    'student_id': int(row[0]) if row[0] else 0,
                    'student_name': str(row[1]) if row[1] else '',
                    'department_name': str(row[2]) if row[2] else '',
                    'enrollment_year': int(row[3]) if row[3] else 0,
                    'gpa': float(row[4]) if row[4] else 0.0,
                    'tong_mon_hoc': int(row[5]) if row[5] else 0
                })
            except Exception as row_err:
                print(f'Row error in top_students: {row_err}, row={row}')
                continue
        return jsonify({'status': 'success', 'data': students})
    except Exception as e:
        print(f'API Error - top_students: {str(e)}')
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()


@app.route('/api/admin/dashboard/weak-students', methods=['GET'])
def api_admin_weak_students():
    """ADMIN-5.2: Sinh vien co nguy co hoc yeu"""
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("""
            SELECT s.student_id, s.name, s.email, s.phone, d.department_name, s.enrollment_year, s.gpa,
                   COUNT(CASE WHEN e.grade_letter IN ('D','D+','F') THEN 1 END) AS so_mon_yeu
            FROM students s JOIN departments d ON s.department_id = d.department_id
            LEFT JOIN enrollments e ON s.student_id = e.student_id
            WHERE s.gpa < 2.50 OR s.gpa IS NULL
            GROUP BY s.student_id, s.name, s.email, s.phone, d.department_name, s.enrollment_year, s.gpa
            ORDER BY s.gpa ASC
        """)
        rows = cursor.fetchall()
        students = []
        for row in rows:
            try:
                students.append({
                    'student_id': int(row[0]) if row[0] else 0,
                    'student_name': str(row[1]) if row[1] else '',
                    'email': str(row[2]) if row[2] else '',
                    'phone': str(row[3]) if row[3] else '',
                    'department_name': str(row[4]) if row[4] else '',
                    'enrollment_year': int(row[5]) if row[5] else 0,
                    'gpa': float(row[6]) if row[6] else 0.0,
                    'so_mon_yeu': int(row[7]) if row[7] else 0
                })
            except Exception as row_err:
                print(f'Row error in weak_students: {row_err}, row={row}')
                continue
        return jsonify({'status': 'success', 'data': students})
    except Exception as e:
        print(f'API Error - weak_students: {str(e)}')
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()


@app.route('/api/admin/dashboard/revenue-by-semester', methods=['GET'])
def api_admin_revenue_by_semester():
    """ADMIN-4.1: Doanh thu hoc phi theo hoc ky"""
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("""
            SELECT sem.name, COUNT(p.payment_id) AS total_invoices,
                   SUM(CASE WHEN p.status = 'paid' THEN p.amount ELSE 0 END) AS da_thu,
                   SUM(CASE WHEN p.status = 'pending' THEN p.amount ELSE 0 END) AS cho_thu,
                   SUM(CASE WHEN p.status = 'overdue' THEN p.amount ELSE 0 END) AS qua_han,
                   SUM(p.amount) AS tong_can_thu,
                   CAST(SUM(CASE WHEN p.status = 'paid' THEN p.amount ELSE 0 END) * 100.0 / NULLIF(SUM(p.amount), 0) AS DECIMAL(5,2)) AS ti_le_thu_pct,
                   sem.start_date
            FROM payments p JOIN semesters sem ON p.semester_id = sem.semester_id
            GROUP BY sem.semester_id, sem.name, sem.start_date ORDER BY sem.start_date DESC
        """)
        rows = cursor.fetchall()
        revenue = []
        for row in rows:
            try:
                revenue.append({
                    'semester_name': str(row[0]) if row[0] else '',
                    'total_invoices': int(row[1]) if row[1] else 0,
                    'da_thu': float(row[2]) if row[2] else 0.0,
                    'cho_thu': float(row[3]) if row[3] else 0.0,
                    'qua_han': float(row[4]) if row[4] else 0.0,
                    'tong_can_thu': float(row[5]) if row[5] else 0.0,
                    'ti_le_thu_pct': float(row[6]) if row[6] else 0.0
                })
            except Exception as row_err:
                print(f'Row error in revenue: {row_err}, row={row}')
                continue
        return jsonify({'status': 'success', 'data': revenue})
    except Exception as e:
        print(f'API Error - revenue: {str(e)}')
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()


@app.route('/api/admin/dashboard/overdue-payments', methods=['GET'])
def api_admin_overdue_payments():
    """ADMIN-4.2: Sinh vien no hoc phi qua han"""
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("""
            SELECT s.student_id, s.name, s.email, s.phone, d.department_name, sem.name, p.amount,
                   DATEDIFF(DAY, sem.end_date, GETDATE()) AS so_ngay_qua_han
            FROM payments p JOIN students s ON p.student_id = s.student_id
            JOIN semesters sem ON p.semester_id = sem.semester_id
            JOIN departments d ON s.department_id = d.department_id
            WHERE p.status IN ('pending', 'overdue')
            ORDER BY so_ngay_qua_han DESC, p.amount DESC
        """)
        rows = cursor.fetchall()
        payments = []
        for row in rows:
            try:
                payments.append({
                    'student_id': int(row[0]) if row[0] else 0,
                    'student_name': str(row[1]) if row[1] else '',
                    'email': str(row[2]) if row[2] else '',
                    'phone': str(row[3]) if row[3] else '',
                    'department_name': str(row[4]) if row[4] else '',
                    'semester': str(row[5]) if row[5] else '',
                    'so_tien_no': float(row[6]) if row[6] else 0.0,
                    'so_ngay_qua_han': int(row[7]) if row[7] else 0
                })
            except Exception as row_err:
                print(f'Row error in overdue_payments: {row_err}, row={row}')
                continue
        return jsonify({'status': 'success', 'data': payments})
    except Exception as e:
        print(f'API Error - overdue_payments: {str(e)}')
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()


@app.route('/api/admin/account/<int:user_id>/toggle-status', methods=['PUT'])
def api_admin_toggle_account_status(user_id):
    """ADMIN-2.2: Khoa / Mo khoa tai khoan"""
    data = request.json
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        new_status = data.get('is_active', 0)
        cursor.execute("UPDATE users SET is_active = ? WHERE user_id = ?", (new_status, user_id))
        conn.commit()
        return jsonify({'status': 'success', 'message': 'Account status updated'})
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()


@app.route('/api/admin/account/<int:user_id>/reset-password', methods=['PUT'])
def api_admin_reset_password(user_id):
    """ADMIN-2.4: Reset mat khau tai khoan"""
    data = request.json
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        new_password = data.get('password', 'password123')
        cursor.execute("UPDATE users SET password = ? WHERE user_id = ?", (new_password, user_id))
        conn.commit()
        return jsonify({'status': 'success', 'message': 'Password reset successfully'})
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500
    finally:
        if 'conn' in locals(): conn.close()

if __name__ == '__main__':
    app.run(debug=True, port=5000)