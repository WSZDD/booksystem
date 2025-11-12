
# 图书管理系统 (BIT-GAUSS-Group2)

这是一个基于 Spring Boot 和 Vue.js 的图书管理系统后端项目。

本项目经过了适配性修改，**同时支持 MySQL 8.0+ 和 GaussDB (PostgreSQL 语法)**，以满足课程设计要求。

## 1. 技术栈

* **后端 (`book-java`)**: Spring Boot, MyBatis-Plus, JDK 1.8, Maven
* **前端 (`book-vue`)**: Vue.js (Vue 2), Element UI, Node.js
* **数据库**: 支持 MySQL 8.0+ 和 GaussDB (类 PostgreSQL)

## 2. 必备环境

1.  **JDK 1.8** (必须是 1.8 版本)
2.  **Maven 3.6+** (用于编译后端)
3.  **Node.js 16** (推荐 v16.x。如果使用 v17 或更高版本，请看前端运行步骤)
4.  **数据库**: MySQL 8.0+ **或** GaussDB

---

## 3. 后端运行 (`book-java`)

### 第 1 步：准备数据库 (二选一)

本项目代码**已配置**为可智能识别 MySQL 和 GaussDB。你只需要准备好其中一个数据库。

#### 选项 A：使用 MySQL (推荐用于本地开发)

1.  登录你的 MySQL 客户端。
2.  创建一个新的数据库 (例如 `book`)：
    ```sql
    CREATE DATABASE IF NOT EXISTS book CHARACTER SET utf8mb4;
    ```
3.  切换到该数据库：
    ```sql
    USE book;
    ```
4.  **导入脚本**：
    * **重要**：不要使用原始的 `book-gauss.sql` 或 `database.sql`。
    * 请使用项目根目录下的 **`book.sql`** 文件。这个文件是**修复版**，包含了所有表、数据、触发器和存储过程。
    * 在 `mysql>` 提示符下执行：
        ```sql
        source /你的项目路径/book-java/book.sql;
        ```

#### 选项 B：使用 GaussDB (用于课程要求)

1.  按照 `book-gauss.sql` 文件顶部的注释，创建用户和数据库。
2.  依次导入 `book-gauss.sql` 和 `database.sql` 脚本，以创建表、函数和触发器。

### 第 2 步：配置后端

1.  打开 `book-java/src/main/resources/application.yml` 文件。
2.  修改 `spring.profiles.active` 的值：
    * 如果你用 MySQL，改为：`active: mysql`
    * 如果你用 GaussDB，改为：`active: gauss`
3.  **配置数据库连接**：
    * **如果用 MySQL**：打开 `application-mysql.yml`，修改 `url`, `username` 和 `password` 为你本地的 MySQL 配置。
    * **如果用 GaussDB**：打开 `application-gauss.yml`，修改 `url`, `username` 和 `password` 为你的 GaussDB 配置。

### 第 3 步：运行后端

* **方法一 (IDE 推荐)**:
    1.  使用 VSCode (需安装 `Extension Pack for Java`) 或 IntelliJ IDEA 打开 `book-java` 文件夹。
    2.  等待 Maven 自动下载所有依赖。
    3.  找到 `src/main/java/book/BookApplication.java` 文件。
    4.  点击 `main` 方法旁的 "Run" (运行) 按钮。
* **方法二 (命令行)**:
    1.  `cd` 到 `book-java` 根目录 (包含 `pom.xml` 的地方)。
    2.  运行 `mvn spring-boot:run`。

后端服务将启动在 `http://localhost:8088`。

---

## 4. 前端运行 (`book-vue`)

### 第 1 步：安装依赖

```bash
cd book-vue
npm install
````

### 第 2 步：配置 API 地址

1.  打开 `book-vue/public/api.config.json` 文件。

2.  修改 `BASE_URL` 为你后端服务的地址 (确保**没有** `/book` 后缀)。

    ```json
    {
      "BASE_URL": "http://localhost:8088"
    }
    ```

### 第 3 步：运行前端

#### ⚠️ 如果你的 Node.js 版本 \>= 17

你**必须**先设置一个环境变量，否则会启动失败 (报 `ERR_OSSL_EVP_UNSUPPORTED` 错误)。

  * **在 Windows (PowerShell) 终端:**
    ```powershell
    $env:NODE_OPTIONS="--openssl-legacy-provider"
    npm run serve
    ```
  * **在 macOS / Linux 终端:**
    ```bash
    export NODE_OPTIONS=--openssl-legacy-provider
    npm run serve
    ```

#### ✅ 如果你的 Node.js 版本 \<= 16 (推荐)

直接运行：

```bash
npm run serve
```

前端服务将启动在 `http://localhost:8081` (或终端提示的其他端口)。

```