# HumanBehaviorAI — Nhóm 3 | Hệ điều hành | 

- Huỳnh Trần Gia Huy - 50.01.103.025
- Thạch Võ Diễm Ngọc - 50.01.103.050
- Trần Ánh Ngọc - 50.01.103.051
- Phùng Thị Mỹ Quyên - 50.01.103.063
- Lê Nguyễn Thùy Trâm - 50.01.103.076

## 1. Yêu cầu

- Windows 10/11 64-bit (backend sử dụng Windows API).
- MSYS2 UCRT64, Git, PostgreSQL Server, Python 3 (để phục vụ frontend).
- Internet và Gemini API key có quyền sử dụng model `gemini-2.5-flash`.
- Cổng 18080 (backend), 8000 (frontend), 5432 (PostgreSQL mặc định).

## 2. Tải mã nguồn

Tải ZIP từ GitHub hoặc clone repository:

```powershell
git clone https://github.com/RINNAT063/HUMANBEHAVIORAI
cd HUMANBEHAVIORAI
```

## 3. Cài thư viện C++

Mở **MSYS2 UCRT64**, không phải MSYS hoặc MINGW64. Cập nhật bằng 
`pacman -Syu`

Mở lại terminal và chạy tiếp nếu được yêu cầu. Sau đó:

```bash
pacman -S --needed mingw-w64-ucrt-x86_64-gcc mingw-w64-ucrt-x86_64-cmake mingw-w64-ucrt-x86_64-ninja mingw-w64-ucrt-x86_64-asio mingw-w64-ucrt-x86_64-cpr mingw-w64-ucrt-x86_64-libpqxx mingw-w64-ucrt-x86_64-openssl
```

Crow headers đã đi kèm mã nguồn. Không cần clone Crow riêng. Cần libpqxx tương thích API `pqxx::params` và C++20.

## 4. Khởi tạo PostgreSQL

Cài PostgreSQL Server, khởi động dịch vụ.
Trong pgAdmin:
    - Kết nối server bằng tài khoản postgre tạo database tên `humanbehaviorai`.
    - Mở Query Tool của **database humanbehaviorai**
    - Mở file `database/schema.sql` --> Execute. Script tạo 5 bảng. Không cần dữ liệu mẫu.

## 5. Cấu hình Gemini

Tại `backend/config.txt`, thay toàn bộ dòng bằng API key của bạn
(CÓ THỂ LẤY TRONG BÀI BÁO CÁO CỦA NHÓM MÌNH (HẠN SỬ DỤNG API ĐÓ LÀ 9/2027))

## 6. Build và chạy backend

Trong MSYS2 UCRT64, chuyển tới thư mục gốc dự án (ví dụ `cd /c/Users/PC/Downloads/HUMANBEHAVIORAIWEB`, thay bằng vị trí thực tế).

```bash
cmake -S backend -B backend/build-pg -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH="$MINGW_PREFIX"
cmake --build backend/build-pg
```

Thiết lập biến môi trường kết nối PostgreSQL trong cùng terminal:

```bash
export PGHOST=localhost
export PGPORT=5432
export PGDATABASE=humanbehaviorai
export PGUSER=postgres
read -rsp 'PostgreSQL password: ' PGPASSWORD; echo
export PGPASSWORD
cd backend/build-pg
./server.exe
```

Kiểm tra thông báo `[DATABASE] Connected successfully!` và truy cập `http://localhost:18080/api/overview/queue` (JSON số lượng tác vụ).

## 7. Chạy frontend

Mở PowerShell khác tại thư mục gốc dự án:

```powershell
py -m http.server 8000 --bind 127.0.0.1 --directory frontend
```

Nếu không có lệnh `py`, dùng `python` thay thế. Mở http://localhost:8000/index.html.

- Thực hiện: tải video MP4 ngắn, chờ kết quả phân tích.
- Giám sát hệ thống: theo dõi trạng thái tác vụ và tài nguyên.
- Tổng quan Monitor: xem thống kê và lịch sử theo thời gian.

Database mới chưa có lịch sử, các số liệu sẽ xuất hiện sau khi chạy phân tích. Hàng đợi đang xử lý nằm trong bộ nhớ; không giả định tác vụ dang dở được phục hồi sau khi tắt backend.

## 8. Lỗi thường gặp

| Lỗi | Cách xử lý |
|---|---|
| crow.h not found | Kiểm tra `backend/Crow/include/crow.h` |
| Không tìm thấy CPR, libpqxx, Asio | Cài thư viện trong UCRT64 và build lại bằng terminal UCRT64 |
| CMakeCache trỏ về máy khác | Xóa thư mục `backend/build-pg` rồi configure lại |
| relation videos does not exist | Chạy schema.sql trong đúng database |
| password authentication failed | Kiểm tra PGUSER, PGPASSWORD và dịch vụ PostgreSQL |
| Cannot open Gemini config.txt | Kiểm tra file và thư mục làm việc |
| Gemini 403/429 | Kiểm tra API key, quyền model, hạn mức và kết nối mạng |
| Frontend không kết nối | Kiểm tra backend đang chạy ở cổng 18080 |

## 9. Cấu trúc mã nguồn

- `backend/src/`: logic server, Gemini, hàng đợi, database và monitor.
- `backend/Crow/include/`: header thư viện Crow, giấy phép ở `backend/Crow/LICENSE`.
- `backend/prompts/`: prompt phân tích video.
- `database/schema.sql`: script khởi tạo database.
- `frontend/`: giao diện web.
- `backend/uploads/`: dữ liệu phát sinh khi chạy (không commit).