#!/bin/bash

# Tên thư mục gốc
ROOT_DIR="project-management-system"

echo "Dang khoi tao du an tai: $ROOT_DIR..."

# 1. Tạo thư mục gốc
mkdir -p $ROOT_DIR
cd $ROOT_DIR

# 2. Tạo file pom.xml gốc (Parent POM)
cat <<EOF > pom.xml
<project xmlns="http://maven.apache.org/POM/4.0.0" 
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>

    <groupId>com.mycompany</groupId>
    <artifactId>project-management-system</artifactId>
    <version>1.0-SNAPSHOT</version>
    <packaging>pom</packaging>

    <modules>
        <module>pm-core-api</module>
        <module>pm-app</module>
        <module>pm-plugin-task</module>
    </modules>

    <properties>
        <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
        <maven.compiler.source>17</maven.compiler.source>
        <maven.compiler.target>17</maven.compiler.target>
        <javafx.version>21</javafx.version>
    </properties>
</project>
EOF

# ---------------------------------------------------------
# MODULE 1: pm-core-api (Chứa Interface & Model dùng chung)
# ---------------------------------------------------------
echo "Tao module: pm-core-api..."
mkdir -p pm-core-api/src/main/java/com/mycompany/pm/core/{api,model}
mkdir -p pm-core-api/src/main/resources

# Tạo pom.xml cho core-api
cat <<EOF > pm-core-api/pom.xml
<project>
    <modelVersion>4.0.0</modelVersion>
    <parent>
        <groupId>com.mycompany</groupId>
        <artifactId>project-management-system</artifactId>
        <version>1.0-SNAPSHOT</version>
    </parent>
    <artifactId>pm-core-api</artifactId>
    
    <dependencies>
        <dependency>
            <groupId>org.openjfx</groupId>
            <artifactId>javafx-controls</artifactId>
            <version>\${javafx.version}</version>
        </dependency>
    </dependencies>
</project>
EOF

# Tạo file Interface mẫu
touch pm-core-api/src/main/java/com/mycompany/pm/core/api/Plugin.java
touch pm-core-api/src/main/java/com/mycompany/pm/core/api/HostContext.java
touch pm-core-api/src/main/java/com/mycompany/pm/core/model/User.java

# ---------------------------------------------------------
# MODULE 2: pm-app (Ứng dụng chính - Main App)
# ---------------------------------------------------------
echo "Tao module: pm-app..."
mkdir -p pm-app/src/main/java/com/mycompany/pm/app/{controller,service,dao,util}
mkdir -p pm-app/src/main/resources/{fxml,styles,db}

# Tạo pom.xml cho app
cat <<EOF > pm-app/pom.xml
<project>
    <modelVersion>4.0.0</modelVersion>
    <parent>
        <groupId>com.mycompany</groupId>
        <artifactId>project-management-system</artifactId>
        <version>1.0-SNAPSHOT</version>
    </parent>
    <artifactId>pm-app</artifactId>

    <dependencies>
        <dependency>
            <groupId>com.mycompany</groupId>
            <artifactId>pm-core-api</artifactId>
            <version>1.0-SNAPSHOT</version>
        </dependency>
        <dependency>
            <groupId>org.openjfx</groupId>
            <artifactId>javafx-fxml</artifactId>
            <version>\${javafx.version}</version>
        </dependency>
        <dependency>
            <groupId>com.h2database</groupId>
            <artifactId>h2</artifactId>
            <version>2.2.224</version>
        </dependency>
    </dependencies>
</project>
EOF

# Tạo file Main và Controller mẫu
touch pm-app/src/main/java/com/mycompany/pm/app/App.java
touch pm-app/src/main/java/com/mycompany/pm/app/controller/MainController.java
touch pm-app/src/main/resources/fxml/main_layout.fxml

# ---------------------------------------------------------
# MODULE 3: pm-plugin-task (Plugin mẫu)
# ---------------------------------------------------------
echo "Tao module: pm-plugin-task..."
mkdir -p pm-plugin-task/src/main/java/com/mycompany/pm/plugin/task
mkdir -p pm-plugin-task/src/main/resources

# Tạo pom.xml cho plugin
cat <<EOF > pm-plugin-task/pom.xml
<project>
    <modelVersion>4.0.0</modelVersion>
    <parent>
        <groupId>com.mycompany</groupId>
        <artifactId>project-management-system</artifactId>
        <version>1.0-SNAPSHOT</version>
    </parent>
    <artifactId>pm-plugin-task</artifactId>

    <dependencies>
        <dependency>
            <groupId>com.mycompany</groupId>
            <artifactId>pm-core-api</artifactId>
            <version>1.0-SNAPSHOT</version>
            <scope>provided</scope> 
        </dependency>
    </dependencies>
</project>
EOF

touch pm-plugin-task/src/main/java/com/mycompany/pm/plugin/task/TaskPluginImpl.java

# ---------------------------------------------------------
# TẠO FILE README.MD (TÀI LIỆU KỸ THUẬT)
# ---------------------------------------------------------
echo "Tao tai lieu README.md..."
cat <<EOF > README.md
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

1.  **View (FXML/JavaFX):** Gửi sự kiện \`onAction\` tới **Controller**.
2.  **Controller (Presentation Layer):**
    * Nhận dữ liệu từ form.
    * Gọi \`Service Interface\` (ví dụ: \`projectService.save(project)\`).
    * *Lưu ý:* Controller không biết gì về SQL hay Database.
3.  **Service Implementation (Business Layer):**
    * Thực hiện validate nghiệp vụ (VD: Tên dự án không được rỗng).
    * Gọi \`DAO Interface\` (ví dụ: \`projectDAO.insert(project)\`).
4.  **DAO Implementation (Data Access Layer):**
    * Mở kết nối JDBC.
    * Chạy câu lệnh SQL (\`INSERT INTO...\`).
    * Trả kết quả ngược lại theo chuỗi gọi.

---

## 3. Hướng dẫn phát triển (Dev Roadmap)

Nếu bạn là dev mới tham gia dự án, hãy code theo trình tự sau để tránh lỗi:

### Giai đoạn 1: Xây dựng Lõi (Core API)
* Định nghĩa \`POJO Model\` (User, Project, Task).
* Định nghĩa \`Plugin Interface\` (các phương thức \`initialize\`, \`shutdown\`).
* Định nghĩa \`HostContext Interface\` (cách Plugin gọi ngược lại App chính).

### Giai đoạn 2: Xây dựng Database & DAO (Backend)
* Thiết kế bảng Database (H2/SQLite).
* Viết các class \`DAOImpl\` sử dụng JDBC để CRUD (Thêm, sửa, xóa) dữ liệu.
* Viết Unit Test nhỏ để đảm bảo lưu được dữ liệu xuống DB.

### Giai đoạn 3: Xây dựng Service & Main App (Kết nối)
* Viết lớp \`PluginManager\` sử dụng \`ServiceLoader\` để tìm các file jar plugin.
* Xây dựng cửa sổ chính (\`MainLayout.fxml\`) với thanh Menu và vùng chứa nội dung (StackPane/BorderPane).

### Giai đoạn 4: Phát triển Plugin (Feature)
* Tạo module mới (ví dụ \`pm-plugin-gantt\`).
* Implement interface \`Plugin\`.
* Tạo UI riêng cho plugin đó và nhúng vào App chính thông qua \`HostContext\`.

---

## 4. Cách chạy dự án
1.  Đảm bảo đã cài **Java JDK 17+** và **Maven**.
2.  Tại thư mục gốc, chạy lệnh:
    \`\`\`bash
    mvn clean install
    \`\`\`
3.  Chạy module App:
    \`\`\`bash
    cd pm-app
    mvn javafx:run
    \`\`\`

EOF

echo "Hoan tat! Du an da duoc tao tai thu muc: $ROOT_DIR"
echo "Hay mo thu muc nay bang IntelliJ IDEA hoac NetBeans (Open Project from POM)."