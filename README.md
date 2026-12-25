# Online Student Registration System

## Live application

**[Open the deployed Student Registration Portal](https://student-registration-postgres-teja.onrender.com/)**

This application is hosted on Render and uses PostgreSQL. The running version is built from the [PostgreSQL deployment branch](https://github.com/chnvsteja/online-student-registration-system/tree/codex/postgresql-deployment), which contains the deployment code and PostgreSQL setup instructions.

The free web service may take a short time to wake up after inactivity. Its free database expires on **24 January 2027**.

The instructions below describe the original MySQL version on the `main` branch.

---

A traditional WAR application (no Spring Boot) with a **Student module** and an **Admin module**.
The UI follows the Abhyas "Student Registration Portal" sample (logo, light-blue inputs with icons, two-column form).

| Layer | Technology |
|---|---|
| Language | Java SE 1.8 (compiler source/target `1.8`) |
| Web | Spring MVC 5.3.39, JSP + JSTL 1.2, Bootstrap 5.3 (CDN), `javax.servlet` 4.0 |
| Persistence | Hibernate ORM 5.6.15 (`javax.persistence`), HikariCP 4.0.3, MySQL Connector/J 8.0.33 |
| Security | BCrypt (spring-security-crypto), HTTP session auth, role checks in a server-side interceptor, CSRF tokens |
| Build / run | Maven (WAR), Apache Tomcat 9, Eclipse IDE for Enterprise Java and Web Developers |

---

## 1. Prerequisites (Windows)

1. **JDK 8 or newer** (JDK 8, 11 or 17 all work – the project always compiles at Java 8 level).
2. **Eclipse IDE for Enterprise Java and Web Developers** (2022-03 or newer; includes m2e and WTP).
3. **Apache Tomcat 9.0.x** – download the ZIP from tomcat.apache.org (must be **9**, not 10/11 – this project uses `javax.*`).
4. **MySQL 8.x** and **MySQL Workbench**.
5. **Internet access** the first time (Maven downloads dependencies; Bootstrap / Font Awesome / Google Fonts load from CDNs in the browser).

## 2. Database setup (do this first)

1. Open **MySQL Workbench**, connect as `root`.
2. *(Only if you already have a `student_db` database)* run the read-only checks at the top of `database/setup.sql`
   (`SHOW TABLES; DESCRIBE students;`) and read the section **"EXISTING students TABLE"** at the bottom of that file.
3. **File → Open SQL Script…** → `database/setup.sql` → review it → press the **lightning bolt** to run.

The script is **non-destructive**: no `DROP`, no `DELETE`, every table is `CREATE TABLE IF NOT EXISTS`, sample rows use `INSERT IGNORE`.
An existing `students` table and its rows are never touched. If your old table lacks some columns, the script lists
the exact additive `ALTER TABLE … ADD COLUMN` statements to run yourself after reviewing them.
Hibernate's automatic schema generation is deliberately **disabled**.

It creates: `departments`, `admins`, `students`, `courses`, `enrollments`, `announcements` (+ 5 sample departments, 6 sample courses, 1 welcome announcement).

## 3. Configure credentials

Edit `src/main/resources/db.properties`:

```properties
db.url=jdbc:mysql://localhost:3306/student_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Kolkata&characterEncoding=UTF-8
db.username=root
db.password=root        # <-- put YOUR MySQL password here
```

Branding (college name, contact details, registration-number prefix) is in `src/main/resources/application.properties`.
The logo is `src/main/webapp/resources/images/logo.png` (replace the file to re-brand).

### First administrator account
On start-up, **if the `admins` table is empty**, one administrator is created from `application.properties`:

```properties
admin.initial.username=admin
admin.initial.password=ChangeMe@2026     # change BEFORE the first run
```

* The password is stored as a **BCrypt hash**; no password is hard-coded in Java.
* After the first successful start, **clear** `admin.initial.password` (leave it empty) and change the password in the portal (*Change Password*).
* Environment-free alternative: leave the password empty, run `com.college.registration.util.HashGenerator`
  (Eclipse: right-click → *Run As → Java Application*), and insert an `admins` row with the printed hash (SQL example is at the end of `setup.sql`).

## 4. Import into Eclipse and run on Tomcat 9

1. **Unzip** `Online_Student_Registration_System_Java8.zip` to a short path, e.g. `C:\work\`.
2. Start Eclipse and choose a workspace.
3. **Window → Preferences → Java → Installed JREs**: make sure a JDK is listed (**Add → Standard VM** and point to your JDK folder if not). Tick it as default.
4. **Window → Preferences → Server → Runtime Environments → Add… → Apache Tomcat v9.0 → Next**, select your Tomcat 9 folder, choose the JDK as the JRE, **Finish**.
5. **File → Import… → Maven → Existing Maven Projects → Next**.
6. **Root Directory → Browse…** and choose `C:\work\Online_Student_Registration_System` (the folder that contains `pom.xml`). Tick `/pom.xml` → **Finish**.
7. Wait for the bottom-right progress bar (**Building workspace / Maven dependencies**) to finish. Check **Window → Show View → Problems** – there should be no red errors.
8. **Java compliance 1.8**: right-click the project → **Properties → Java Compiler** → *Compiler compliance level* = **1.8**, untick *Use compliance from execution environment* if needed → **Apply**.
   (The project already ships with these settings; this step just confirms them.)
   If Eclipse shows the wrong JRE: **Properties → Java Build Path → Libraries → JRE System Library → Edit → Workspace default JRE (a JDK)**.
9. Right-click the project → **Maven → Update Project…** → tick **Force Update of Snapshots/Releases** → **OK**.
10. Right-click the project → **Run As → Run on Server** → choose **Tomcat v9.0 Server** → **Next** → make sure `student-registration` is under *Configured* → **Finish**.
11. Open **http://localhost:8080/student-registration/** in a browser (the Eclipse internal browser also works).

## 5. Application URLs

| Page | URL (prefix `http://localhost:8080/student-registration`) |
|---|---|
| Home | `/` |
| Student registration | `/register` |
| Student login | `/login` |
| Available courses (public) | `/courses` |
| Help & contact | `/help` |
| Admin login | `/admin/login` |
| Student area | `/student/dashboard`, `/student/profile`, `/student/courses`, `/student/enrollments`, `/student/history`, `/student/announcements` |
| Admin area | `/admin/dashboard`, `/admin/students`, `/admin/departments`, `/admin/courses`, `/admin/enrollments`, `/admin/announcements`, `/admin/password` |

## 6. Quick walkthrough
1. Log in as admin (`admin` / the password from `application.properties`).
2. Check **Departments** and **Courses** (sample data from `setup.sql`), adjust deadlines if they have passed.
3. In a private window open `/register`, register a student (pick *Semester 1*), then log in.
4. **Browse Courses → Enroll** (status *Pending*).
5. As admin: **Enrollments → Review → Approve** (seat is reserved) or **Reject** (remarks required). The student sees the result on the dashboard and in *Registration History*.

## 7. Features

**Student:** registration with generated registration number (e.g. `ABH202600001`), email/regno login, dashboard (profile, department, program, semester, enrolled courses, notifications, announcements), profile edit (restricted fields are read-only), secure password change, browse/enroll/cancel courses, statuses *Pending / Approved / Rejected / Cancelled*, full registration history with remarks.

**Admin:** live dashboard statistics from the database; searchable, filterable, paginated student list; student detail/edit; soft activate/deactivate; password reset; CSV export (no password hashes); department and course CRUD with activate/deactivate rules; enrollment review with approve/reject, remarks, decision date and deciding administrator; announcements with publish/unpublish and publication/expiry dates.

## 8. Security design
* BCrypt (cost 10) for students and admins; unknown-user logins cost the same time as wrong passwords.
* Server-side authentication + role check on **every** `/student/**` and `/admin/**` URL (`SecurityInterceptor`), plus an "account still active" re-check per request.
* CSRF synchroniser token on every POST (hidden `_csrf` field); session id is rotated at login (session-fixation protection); HttpOnly session cookie; logout invalidates the session.
* 5 failed logins per account/IP lock the login for 15 minutes.
* All output is escaped with `<c:out>`; all queries use Hibernate named parameters; CSV export neutralises spreadsheet formulas.
* Generic error pages – stack traces are only written to the Tomcat log.
* Enrollment approval, cancellation and course edits take a row lock on the course (`SELECT … FOR UPDATE`) inside one transaction, so seat counts, duplicate checks and "already decided" checks are race-free.

## 9. Tests
`src/test/java` contains JUnit 4 tests for validation rules, dates/academic year, paging, CSV/query helpers, login lock-out and status parsing.
Run in Eclipse: right-click the project → **Run As → JUnit Test**, or `mvn test`.
Build a deployable WAR: `mvn clean package` → `target/student-registration.war` (copy into Tomcat's `webapps`).

## 10. Troubleshooting

| Symptom | Fix |
|---|---|
| Red errors / "Missing artifact" after import | Internet/proxy issue. Check **Window → Preferences → Maven → User Settings** and Eclipse proxy settings, then **Maven → Update Project (Force Update)**. |
| `Unsupported major.minor` / wrong Java version | Project must use compiler compliance **1.8** (step 8) and a JDK, not a JRE. |
| Tomcat 9 not offered in *Run on Server* | Add it under *Preferences → Server → Runtime Environments* (step 4). Tomcat 10+ will **not** work (`javax` vs `jakarta`). |
| HTTP 404 on `/student-registration/` | Check *Servers* view → the module is deployed; the Console must show "Server startup". Context path is in project **Properties → Web Project Settings**. |
| `Access denied for user 'root'` / `Communications link failure` | Wrong `db.username` / `db.password` / URL, or MySQL service not running. |
| `Table 'student_db.xxx' doesn't exist` | `database/setup.sql` has not been run. |
| `Unknown column …` for `students` | Your old table lacks columns – follow the "EXISTING students TABLE" section of `setup.sql`. |
| "Could not seed the initial administrator" in console | Tables missing (run `setup.sql`), or `admin.initial.password` fails the policy (8+ chars, letters and digits). |
| Cannot log in as admin after changing `application.properties` | The seed only runs when the `admins` table is **empty**; change the password in the portal, or delete the row in Workbench and restart. |
| Page looks unstyled | Bootstrap/Font Awesome load from CDNs; the browser needs internet access. |
| Port 8080 in use | Double-click the server in the *Servers* view → change the HTTP port. |
| Legacy students cannot log in | They have no password hash. An administrator opens the student → **Reset password**. |

## 11. Project layout
```
Online_Student_Registration_System/
├─ pom.xml  .project  .classpath  .settings/        (Eclipse + Maven)
├─ database/setup.sql                               (non-destructive schema + sample data)
├─ src/main/java/com/college/registration/
│  ├─ config/ (AppConfig, WebConfig)   ├─ controller/   ├─ service/   ├─ dao/
│  ├─ entity/                          ├─ interceptor/  └─ util/
├─ src/main/resources/ (db.properties, application.properties)
├─ src/main/webapp/ (WEB-INF/web.xml, WEB-INF/views/{common,public,student,admin,error}, resources/{css,js,images})
└─ src/test/java/…
```
