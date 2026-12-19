# Student Feedback System

A Java web application built with **JSP, Servlets, JDBC, MySQL, and MVC architecture** where students can register, log in, and submit course feedback, and administrators can review, filter, search, delete, and export responses.

## Live Demo

- **Always-on Interactive Preview (GitHub Pages):**  
  https://vankalapatinarendrakumar959-cpu.github.io/student-feedback-system/
- *(The live preview runs in the browser with sample data saved in `localStorage`. For the full Java + Tomcat + MySQL backend, see the setup options below.)*

## Features

**Student Module**
- Student registration and login with `HttpSession` tracking
- Feedback form with pre-filled Name, Roll No, and Course fields
- 1–5 star rating selector and live character counter (min 10 characters)
- Confirmation summary page after submission
- Personal feedback history page

**Admin Module**
- Separate admin login and protected dashboard (`AuthFilter` blocks unauthenticated access)
- Summary counts: total submissions, registered students, and average rating
- Filter feedback by course and search live across entries
- Delete records and export visible rows to CSV

**Architecture & Security**
- MVC separation: JavaBeans (`model/`), JDBC DAOs (`dao/`), Servlets (`controller/`), JSP views (`webapp/`)
- All SQL queries use `PreparedStatement`
- HTML output escaping via `HtmlUtil.escape()` to prevent XSS
- `Cache-Control: no-cache, no-store, must-revalidate` headers on protected pages and logout

## Demo Accounts

| Role | Login Field | Password |
| :--- | :--- | :--- |
| Admin | Username: `admin` | `admin123` |
| Student | Roll No: `2026CS101` | `password123` |
| Student | Roll No: `2026IT102` | `password123` |

You can also register a new student account from the registration page.

## Tech Stack

- **Backend:** Java 17, Servlets 4.0, JSP 2.3, JSTL 1.2
- **Database:** MySQL 8 (`mysql-connector-j` 8.3.0)
- **Server:** Apache Tomcat 9
- **Build:** Maven
- **Frontend:** HTML, CSS, JavaScript

## Project Structure

```text
student-feedback-system/
├── sql/
│   └── schema.sql               # MySQL tables and sample data
├── src/main/
│   ├── java/com/feedback/
│   │   ├── model/               # Student, Feedback, Admin beans
│   │   ├── dao/                 # DBConnection, StudentDAO, FeedbackDAO, AdminDAO
│   │   ├── controller/          # Login, Register, Feedback, AdminDashboard, Logout servlets
│   │   ├── filter/              # AuthFilter for protected routes
│   │   └── util/                # HtmlUtil for output escaping
│   └── webapp/
│       ├── WEB-INF/web.xml
│       ├── css/style.css
│       ├── js/main.js
│       └── *.jsp                # Student, admin, and error pages
├── docs/                        # Static interactive preview for GitHub Pages
├── Dockerfile                   # Multi-stage Maven + Tomcat 9 image
├── docker-compose.yml           # Local Tomcat + MySQL stack
├── render.yaml                  # Render Blueprint for cloud deployment
└── pom.xml
```

## Database Setup

1. Start MySQL 8.
2. Import the schema and sample rows:
   ```bash
   mysql -u root -p < sql/schema.sql
   ```
3. Database connection settings default to `localhost:3306/student_feedback_db` with user `root` and empty password. Override them using environment variables (or JVM `-D` properties):
   - `DB_URL`
   - `DB_USER`
   - `DB_PASSWORD`

## Running Locally

### Option 1: Docker Compose (fastest for full Tomcat + MySQL)

```bash
docker compose up --build
```

Then open `http://localhost:8080/`.

### Option 2: Maven + Apache Tomcat 9

```bash
mvn clean package
```

Copy `target/student-feedback-system.war` into Tomcat 9's `webapps/` folder, start Tomcat, and visit `http://localhost:8080/student-feedback-system/`.

### Option 3: Eclipse / IntelliJ IDEA

1. Import the folder as an **Existing Maven Project**.
2. Add **Apache Tomcat 9** as the server runtime.
3. Run the project on the server.

## Deploying the Full Java Backend on Render

This repository includes a `Dockerfile` and `render.yaml` Blueprint for [Render](https://render.com/).

1. Create a hosted MySQL 8 database (for example on Aiven, TiDB Cloud, or Clever Cloud) and run `sql/schema.sql` on it.
2. In Render, choose **New -> Blueprint**, connect this GitHub repo, and set `DB_URL`, `DB_USER`, and `DB_PASSWORD`.
3. Render builds the WAR with Maven inside Docker and serves it on Tomcat 9.
