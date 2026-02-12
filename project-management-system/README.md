# Project Management System (Java Core + JavaFX Modular)

## 1. Tổng quan Kiến trúc
Dự án được xây dựng theo mô hình **Modular Monolith** với kiến trúc **Plugin-based**.
Hệ thống không sử dụng framework nặng (Spring) mà sử dụng Java Core thuần túy để quản lý Dependency Injection và Module Loading.

### Cấu trúc Module
* **pm-core-api**: Chứa các "Luật chơi" (Interfaces). Không chứa logic nghiệp vụ, chỉ chứa các bản thiết kế (Model, Interface Plugin).
* **pm-app**: Ứng dụng chính (Host). Chịu trách nhiệm khởi động JavaFX, kết nối Database, và nạp các Plugin.
* **pm-plugin-task**: Một ví dụ về Plugin (Module con). Chứa logic quản lý Task, có giao diện riêng, được nạp động vào App chính.

---

## 2. Luồng hoạt động (Data Flow)

Khi một hành động diễn ra (ví dụ: Người dùng bấm nút "Lưu dự án"), luồng đi như sau:

1.  **View (FXML/JavaFX):** Gửi sự kiện `onAction` tới **Controller**.
2.  **Controller (Presentation Layer):**
    * Nhận dữ liệu từ form.
    * Gọi `Service Interface` (ví dụ: `projectService.save(project)`).
    * *Lưu ý:* Controller không biết gì về SQL hay Database.
3.  **Service Implementation (Business Layer):**
    * Thực hiện validate nghiệp vụ (VD: Tên dự án không được rỗng).
    * Gọi `DAO Interface` (ví dụ: `projectDAO.insert(project)`).
4.  **DAO Implementation (Data Access Layer):**
    * Mở kết nối JDBC.
    * Chạy câu lệnh SQL (`INSERT INTO...`).
    * Trả kết quả ngược lại theo chuỗi gọi.

---

## 3. Hướng dẫn phát triển (Dev Roadmap)

Nếu bạn là dev mới tham gia dự án, hãy code theo trình tự sau để tránh lỗi:

### Giai đoạn 1: Xây dựng Lõi (Core API)
* Định nghĩa `POJO Model` (User, Project, Task).
* Định nghĩa `Plugin Interface` (các phương thức `initialize`, `shutdown`).
* Định nghĩa `HostContext Interface` (cách Plugin gọi ngược lại App chính).

### Giai đoạn 2: Xây dựng Database & DAO (Backend)
* Thiết kế bảng Database (H2/SQLite).
* Viết các class `DAOImpl` sử dụng JDBC để CRUD (Thêm, sửa, xóa) dữ liệu.
* Viết Unit Test nhỏ để đảm bảo lưu được dữ liệu xuống DB.

### Giai đoạn 3: Xây dựng Service & Main App (Kết nối)
* Viết lớp `PluginManager` sử dụng `ServiceLoader` để tìm các file jar plugin.
* Xây dựng cửa sổ chính (`MainLayout.fxml`) với thanh Menu và vùng chứa nội dung (StackPane/BorderPane).

### Giai đoạn 4: Phát triển Plugin (Feature)
* Tạo module mới (ví dụ `pm-plugin-gantt`).
* Implement interface `Plugin`.
* Tạo UI riêng cho plugin đó và nhúng vào App chính thông qua `HostContext`.

---

## 4. Cách chạy dự án
1.  Đảm bảo đã cài **Java JDK 17+** và **Maven**.
2.  Tại thư mục gốc, chạy lệnh:
    ```bash
    mvn clean install
    ```
3.  Chạy module App:
    ```bash
    cd pm-app
    mvn javafx:run
    ```

