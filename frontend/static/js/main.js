document.addEventListener("DOMContentLoaded", function() {
    // 1. Logic ẩn/hiện mật khẩu (Đã giữ nguyên)
    const eyeIcon = document.getElementById("eyeIcon");
    const passwordInput = document.getElementById("password");
    if(eyeIcon && passwordInput) {
        eyeIcon.addEventListener("click", function () {
            const type = passwordInput.getAttribute("type") === "password" ? "text" : "password";
            passwordInput.setAttribute("type", type);
            this.classList.toggle("fa-eye");
            this.classList.toggle("fa-eye-slash");
        });
    }
});

// ==========================================
// CÁC HÀM GỌI API THỰC TẾ (LƯU VÀO DATABASE)
// ==========================================

// 2. Logic Đăng ký môn (Đã nâng cấp API)
async function processEnrollment(btnElement, courseId, status, studentId, semesterId) {
    if(status !== 'open') {
        alert(`Lớp ${courseId} đầy. Đã chuyển vào Waitlist.`);
        btnElement.innerText = "Waitlisted";
        return;
    }

    btnElement.innerText = "Processing...";
    btnElement.disabled = true;

    try {
        const response = await fetch('/api/enroll', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
                student_id: studentId || 1, // Mặc định ID 1 nếu chưa truyền
                course_id: courseId,   
                semester_id: semesterId || 3 // Mặc định kỳ 3
            })
        });

        const result = await response.json();

        if (response.ok && result.status === 'success') {
            alert(`Đăng ký thành công mã lớp: ${courseId}`);
            btnElement.innerText = "Enrolled";
            btnElement.style.backgroundColor = "#28a745";
        } else {
            alert(`Lỗi: ${result.message}`);
            btnElement.innerText = "Enroll";
            btnElement.disabled = false;
        }
    } catch (error) {
        alert("Lỗi kết nối máy chủ SQL!");
        btnElement.innerText = "Enroll";
        btnElement.disabled = false;
    }
}

// 3. Logic Lưu điểm (Đã nâng cấp API)
async function saveAcademicData(btnElement) {
    const gradeInputs = document.querySelectorAll('.grade-input');
    let scoreInput = 0;

    // Kiểm tra dữ liệu hợp lệ trước
    for (let input of gradeInputs) {
        let val = parseFloat(input.value);
        if (val < 0 || val > 10 || isNaN(val)) {
            alert("Lỗi: Điểm phải từ 0-10!");
            input.style.borderColor = "red";
            return;
        }
        scoreInput = val; // Lấy tạm 1 giá trị để demo
    }

    btnElement.innerHTML = "Syncing...";
    btnElement.disabled = true;

    try {
        const response = await fetch(`/api/enrollments/1/grade`, {
            method: 'PUT',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
                score: parseFloat(scoreInput),
                grade_letter: getGradeLetter(scoreInput)
            })
        });

        const result = await response.json();

        if (response.ok && result.status === 'success') {
            alert("Đồng bộ điểm lên Database thành công!");
            btnElement.innerHTML = "Saved";
            btnElement.style.backgroundColor = "#28a745";
        } else {
            alert(`Lỗi khi lưu điểm: ${result.message}`);
            btnElement.innerHTML = "Save & Sync to Azure";
            btnElement.disabled = false;
        }
    } catch (error) {
        alert("Lỗi kết nối CSDL!");
        btnElement.innerHTML = "Save & Sync to Azure";
        btnElement.disabled = false;
    }
}

function getGradeLetter(score) {
    if (score >= 8.5) return 'A';
    if (score >= 7.0) return 'B';
    if (score >= 5.5) return 'C';
    if (score >= 4.0) return 'D';
    return 'F';
}

// ==========================================
// CÁC HÀM MÔ PHỎNG (DÀNH CHO BÁO CÁO GIAO DIỆN)
// ==========================================

// 4. Logic Thanh toán Học phí (Giữ nguyên bản cũ của bạn)
function processPayment(btnElement) {
    btnElement.innerText = "Connecting VNPay...";
    btnElement.disabled = true;
    
    // Giả lập độ trễ mạng 1 giây để giống thật
    setTimeout(() => {
        alert("Thanh toán thành công! Hệ thống đã ghi nhận học phí.");
        btnElement.innerText = "Paid";
        btnElement.style.backgroundColor = "#28a745";
        
        const totalDueElement = document.getElementById('totalDue');
        if(totalDueElement) {
            totalDueElement.innerText = "0 VND";
            totalDueElement.style.color = "#28a745";
        }
    }, 1000);
}