# API ROUTES CHO ADMIN DASHBOARD ANALYTICS

from flask import jsonify

def register_admin_routes(app):
    """Register admin dashboard analytics routes"""
    
    @app.route('/api/admin/dashboard/departments', methods=['GET'])
    def api_admin_departments_stats():
        """ADMIN-1.2: Thong ke sinh vien theo tung khoa"""
        from app import get_db_connection
        try:
            conn = get_db_connection()
            cursor = conn.cursor()
            cursor.execute("""
                SELECT
                    d.department_name,
                    COUNT(s.student_id) AS total_students,
                    COUNT(CASE WHEN s.enrollment_year = YEAR(GETDATE()) THEN 1 END) AS new_students_this_year,
                    ROUND(AVG(s.gpa), 2) AS avg_gpa
                FROM departments d
                LEFT JOIN students s ON d.department_id = s.department_id
                GROUP BY d.department_id, d.department_name
                ORDER BY total_students DESC
            """)
            rows = cursor.fetchall()
            departments = []
            for row in rows:
                departments.append({
                    'department_name': row[0],
                    'total_students': row[1] or 0,
                    'new_students_this_year': row[2] or 0,
                    'avg_gpa': float(row[3]) if row[3] else 0.0
                })
            return jsonify({'status': 'success', 'data': departments})
        except Exception as e:
            return jsonify({'status': 'error', 'message': str(e)}), 500
        finally:
            if 'conn' in locals(): conn.close()

    @app.route('/api/admin/dashboard/gpa-distribution', methods=['GET'])
    def api_admin_gpa_distribution():
        """ADMIN-1.3: Phan phoi GPA toan truong"""
        from app import get_db_connection
        try:
            conn = get_db_connection()
            cursor = conn.cursor()
            cursor.execute("""
                SELECT
                    CASE
                        WHEN gpa >= 3.60 THEN 'Xuat sac (>=3.60)'
                        WHEN gpa >= 3.20 THEN 'Gioi (3.20-3.59)'
                        WHEN gpa >= 2.50 THEN 'Kha (2.50-3.19)'
                        WHEN gpa >= 2.00 THEN 'Trung binh (2.00-2.49)'
                        ELSE 'Yeu (<2.00)'
                    END AS hoc_luc,
                    COUNT(*) AS so_sinh_vien,
                    CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER() AS DECIMAL(5,2)) AS phan_tram
                FROM students
                WHERE gpa IS NOT NULL
                GROUP BY
                    CASE
                        WHEN gpa >= 3.60 THEN 'Xuat sac (>=3.60)'
                        WHEN gpa >= 3.20 THEN 'Gioi (3.20-3.59)'
                        WHEN gpa >= 2.50 THEN 'Kha (2.50-3.19)'
                        WHEN gpa >= 2.00 THEN 'Trung binh (2.00-2.49)'
                        ELSE 'Yeu (<2.00)'
                    END
                ORDER BY MIN(gpa) DESC
            """)
            rows = cursor.fetchall()
            distribution = []
            for row in rows:
                distribution.append({
                    'hoc_luc': row[0],
                    'so_sinh_vien': row[1] or 0,
                    'phan_tram': float(row[2]) if row[2] else 0.0
                })
            return jsonify({'status': 'success', 'data': distribution})
        except Exception as e:
            return jsonify({'status': 'error', 'message': str(e)}), 500
        finally:
            if 'conn' in locals(): conn.close()

    @app.route('/api/admin/dashboard/top-students', methods=['GET'])
    def api_admin_top_students():
        """ADMIN-5.1: Top 10 sinh vien xuat sac"""
        from app import get_db_connection
        try:
            conn = get_db_connection()
            cursor = conn.cursor()
            cursor.execute("""
                SELECT TOP 10
                    s.student_id, s.name, d.department_name, s.enrollment_year, s.gpa,
                    COUNT(e.enroll_id) AS tong_mon_hoc
                FROM students s
                JOIN departments d ON s.department_id = d.department_id
                LEFT JOIN enrollments e ON s.student_id = e.student_id AND e.status = 'completed'
                GROUP BY s.student_id, s.name, d.department_name, s.enrollment_year, s.gpa
                ORDER BY s.gpa DESC
            """)
            rows = cursor.fetchall()
            students = []
            for i, row in enumerate(rows, 1):
                students.append({
                    'xep_hang': i,
                    'student_id': row[0],
                    'student_name': row[1],
                    'department_name': row[2],
                    'enrollment_year': row[3],
                    'gpa': float(row[4]) if row[4] else 0.0,
                    'tong_mon_hoc': row[5] or 0
                })
            return jsonify({'status': 'success', 'data': students})
        except Exception as e:
            return jsonify({'status': 'error', 'message': str(e)}), 500
        finally:
            if 'conn' in locals(): conn.close()

    @app.route('/api/admin/dashboard/weak-students', methods=['GET'])
    def api_admin_weak_students():
        """ADMIN-5.2: Sinh vien co nguy co hoc yeu"""
        from app import get_db_connection
        try:
            conn = get_db_connection()
            cursor = conn.cursor()
            cursor.execute("""
                SELECT
                    s.student_id, s.name, s.email, s.phone, d.department_name,
                    s.enrollment_year, s.gpa,
                    COUNT(CASE WHEN e.grade_letter IN ('D','D+','F') THEN 1 END) AS so_mon_yeu
                FROM students s
                JOIN departments d ON s.department_id = d.department_id
                LEFT JOIN enrollments e ON s.student_id = e.student_id
                WHERE s.gpa < 2.50 OR s.gpa IS NULL
                GROUP BY s.student_id, s.name, s.email, s.phone, d.department_name, s.enrollment_year, s.gpa
                ORDER BY s.gpa ASC
            """)
            rows = cursor.fetchall()
            students = []
            for row in rows:
                students.append({
                    'student_id': row[0],
                    'student_name': row[1],
                    'email': row[2],
                    'phone': row[3],
                    'department_name': row[4],
                    'enrollment_year': row[5],
                    'gpa': float(row[6]) if row[6] else 0.0,
                    'so_mon_yeu': row[7] or 0
                })
            return jsonify({'status': 'success', 'data': students})
        except Exception as e:
            return jsonify({'status': 'error', 'message': str(e)}), 500
        finally:
            if 'conn' in locals(): conn.close()

    @app.route('/api/admin/dashboard/revenue-by-semester', methods=['GET'])
    def api_admin_revenue_by_semester():
        """ADMIN-4.1: Doanh thu hoc phi theo hoc ky"""
        from app import get_db_connection
        try:
            conn = get_db_connection()
            cursor = conn.cursor()
            cursor.execute("""
                SELECT
                    sem.name,
                    COUNT(p.payment_id) AS total_invoices,
                    SUM(CASE WHEN p.status = 'paid' THEN p.amount ELSE 0 END) AS da_thu,
                    SUM(CASE WHEN p.status = 'pending' THEN p.amount ELSE 0 END) AS cho_thu,
                    SUM(CASE WHEN p.status = 'overdue' THEN p.amount ELSE 0 END) AS qua_han,
                    SUM(p.amount) AS tong_can_thu,
                    CAST(
                        SUM(CASE WHEN p.status = 'paid' THEN p.amount ELSE 0 END) * 100.0
                        / NULLIF(SUM(p.amount), 0)
                    AS DECIMAL(5,2)) AS ti_le_thu_pct
                FROM payments p
                JOIN semesters sem ON p.semester_id = sem.semester_id
                GROUP BY sem.semester_id, sem.name, sem.start_date
                ORDER BY sem.start_date DESC
            """)
            rows = cursor.fetchall()
            revenue = []
            for row in rows:
                revenue.append({
                    'semester_name': row[0],
                    'total_invoices': row[1] or 0,
                    'da_thu': row[2] or 0,
                    'cho_thu': row[3] or 0,
                    'qua_han': row[4] or 0,
                    'tong_can_thu': row[5] or 0,
                    'ti_le_thu_pct': float(row[6]) if row[6] else 0.0
                })
            return jsonify({'status': 'success', 'data': revenue})
        except Exception as e:
            return jsonify({'status': 'error', 'message': str(e)}), 500
        finally:
            if 'conn' in locals(): conn.close()

    @app.route('/api/admin/dashboard/overdue-payments', methods=['GET'])
    def api_admin_overdue_payments():
        """ADMIN-4.2: Sinh vien no hoc phi qua han"""
        from app import get_db_connection
        try:
            conn = get_db_connection()
            cursor = conn.cursor()
            cursor.execute("""
                SELECT
                    s.student_id, s.name, s.email, s.phone, d.department_name,
                    sem.name, p.amount,
                    DATEDIFF(DAY, sem.end_date, GETDATE()) AS so_ngay_qua_han
                FROM payments p
                JOIN students s ON p.student_id = s.student_id
                JOIN semesters sem ON p.semester_id = sem.semester_id
                JOIN departments d ON s.department_id = d.department_id
                WHERE p.status IN ('pending', 'overdue')
                ORDER BY so_ngay_qua_han DESC, p.amount DESC
            """)
            rows = cursor.fetchall()
            payments = []
            for row in rows:
                payments.append({
                    'student_id': row[0],
                    'student_name': row[1],
                    'email': row[2],
                    'phone': row[3],
                    'department_name': row[4],
                    'semester': row[5],
                    'so_tien_no': row[6] or 0,
                    'so_ngay_qua_han': row[7] or 0
                })
            return jsonify({'status': 'success', 'data': payments})
        except Exception as e:
            return jsonify({'status': 'error', 'message': str(e)}), 500
        finally:
            if 'conn' in locals(): conn.close()

    @app.route('/api/admin/dashboard/low-enrolled-courses', methods=['GET'])
    def api_admin_low_enrolled_courses():
        """ADMIN-3.4: Cac mon hoc it sinh vien"""
        from app import get_db_connection
        try:
            conn = get_db_connection()
            cursor = conn.cursor()
            cursor.execute("""
                SELECT
                    c.course_id, c.course_name, sem.name, t.name, c.credits,
                    COUNT(e.student_id) AS enrolled_count
                FROM courses c
                JOIN semesters sem ON c.semester_id = sem.semester_id
                JOIN teachers t ON c.teacher_id = t.teacher_id
                LEFT JOIN enrollments e ON c.course_id = e.course_id AND e.status != 'dropped'
                WHERE sem.status IN ('active', 'upcoming')
                GROUP BY c.course_id, c.course_name, sem.name, t.name, c.credits
                HAVING COUNT(e.student_id) < 5
                ORDER BY enrolled_count ASC
            """)
            rows = cursor.fetchall()
            courses = []
            for row in rows:
                courses.append({
                    'course_id': row[0],
                    'course_name': row[1],
                    'semester': row[2],
                    'teacher': row[3],
                    'credits': row[4],
                    'enrolled_count': row[5] or 0
                })
            return jsonify({'status': 'success', 'data': courses})
        except Exception as e:
            return jsonify({'status': 'error', 'message': str(e)}), 500
        finally:
            if 'conn' in locals(): conn.close()

    @app.route('/api/admin/account/<int:user_id>/toggle-status', methods=['PUT'])
    def api_admin_toggle_account_status(user_id):
        """ADMIN-2.2: Khoa / Mo khoa tai khoan"""
        from flask import request
        from app import get_db_connection
        data = request.json
        try:
            conn = get_db_connection()
            cursor = conn.cursor()
            
            new_status = data.get('is_active', 0)
            cursor.execute("""
                UPDATE users SET is_active = ? WHERE user_id = ?
            """, (new_status, user_id))
            conn.commit()
            
            return jsonify({'status': 'success', 'message': 'Account status updated successfully'})
        except Exception as e:
            return jsonify({'status': 'error', 'message': str(e)}), 500
        finally:
            if 'conn' in locals(): conn.close()

    @app.route('/api/admin/account/<int:user_id>/reset-password', methods=['PUT'])
    def api_admin_reset_password(user_id):
        """ADMIN-2.4: Reset mat khau tai khoan"""
        from flask import request
        from app import get_db_connection
        data = request.json
        try:
            conn = get_db_connection()
            cursor = conn.cursor()
            
            new_password = data.get('password', 'password123')
            cursor.execute("""
                UPDATE users SET password = ? WHERE user_id = ?
            """, (new_password, user_id))
            conn.commit()
            
            return jsonify({'status': 'success', 'message': 'Password reset successfully'})
        except Exception as e:
            return jsonify({'status': 'error', 'message': str(e)}), 500
        finally:
            if 'conn' in locals(): conn.close()
