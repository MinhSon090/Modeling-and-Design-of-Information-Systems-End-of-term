# Đề tài và môn học
Môn: Modeling and design of information systems
Topic 4. Requirements Modeling and System Design for a Cloud-Based Student Information System

# 🚀 Quick Start

## Windows
```bash
setup_database.bat
python backend/app.py
```

## Linux/Mac
```bash
chmod +x setup_database.sh
./setup_database.sh
python backend/app.py
```

# Cấu trúc thư mục
```
StudentInformationSystem/
├── frontend/             # Nhóm Frontend
│   ├── static/           # CSS, ảnh, JavaScript
│   ├── templates/        # Các file HTML (Flask yêu cầu để folder này)
│   └── docs.md           # Giải thích
├── backend/              # Nhóm Backend
│   ├── app.py            # File chạy chính của Flask
│   ├── setup_database.py # Script auto setup database
│   ├── SETUP.md          # Hướng dẫn setup chi tiết
│   ├── requirements.txt  # Danh sách thư viện (Flask, pyodbc...)
│   └── docs.md           # Giải thích
├── database/             # Nhóm Database
│   ├── scripts/          # Các file .sql (Create table, Insert data)
│   ├── diagrams/         # Ảnh ERD, sơ đồ quan hệ
│   └── docs.md           # Giải thích các bảng và kiểu dữ liệu
├── setup_database.bat    # Windows setup script
├── setup_database.sh     # Linux/Mac setup script
└── README.md             # Hướng dẫn chạy hệ thống
```
