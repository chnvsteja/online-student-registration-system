-- =====================================================================
--  Online Student Registration System  -  database/setup.sql
--  MySQL 8.x   |   database: student_db
--
--  NON-DESTRUCTIVE: this script never drops a database or a table and
--  never deletes rows. Every CREATE uses IF NOT EXISTS and every seed
--  INSERT is guarded, so it is safe to run on an existing student_db.
--  REVIEW IT BEFORE RUNNING (MySQL Workbench: File > Open SQL Script).
-- =====================================================================

CREATE DATABASE IF NOT EXISTS student_db
    CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE student_db;

-- ---------------------------------------------------------------------
-- STEP 0 (optional, read-only): inspect an EXISTING students table first
-- ---------------------------------------------------------------------
--   SHOW TABLES;
--   DESCRIBE students;
--   SHOW CREATE TABLE students;
--   SELECT COUNT(*) FROM students;

-- ---------------------------------------------------------------------
-- 1. departments
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS departments (
    id          BIGINT       NOT NULL AUTO_INCREMENT,
    code        VARCHAR(20)  NOT NULL,
    name        VARCHAR(120) NOT NULL,
    description VARCHAR(500) NULL,
    is_active   TINYINT(1)   NOT NULL DEFAULT 1,
    created_at  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_departments_code (code),
    UNIQUE KEY uk_departments_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- 2. admins
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS admins (
    id            BIGINT       NOT NULL AUTO_INCREMENT,
    username      VARCHAR(50)  NOT NULL,
    full_name     VARCHAR(120) NOT NULL,
    email         VARCHAR(150) NOT NULL,
    password_hash VARCHAR(100) NOT NULL,
    is_active     TINYINT(1)   NOT NULL DEFAULT 1,
    created_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_admins_username (username),
    UNIQUE KEY uk_admins_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- 3. students   (created ONLY if it does not already exist)
--    If you already have a students table it is left completely untouched;
--    see "EXISTING students TABLE" at the end of this file.
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS students (
    id                  BIGINT       NOT NULL AUTO_INCREMENT,
    registration_number VARCHAR(30)  NOT NULL,
    first_name          VARCHAR(60)  NOT NULL,
    last_name           VARCHAR(60)  NOT NULL,
    email               VARCHAR(150) NOT NULL,
    phone               VARCHAR(20)  NOT NULL,
    gender              VARCHAR(10)  NOT NULL,
    date_of_birth       DATE         NOT NULL,
    address             VARCHAR(500) NOT NULL,
    department_id       BIGINT       NOT NULL,
    program             VARCHAR(120) NOT NULL,
    current_semester    INT          NOT NULL DEFAULT 1,
    academic_year       VARCHAR(9)   NOT NULL,
    password_hash       VARCHAR(100) NOT NULL,
    is_active           TINYINT(1)   NOT NULL DEFAULT 1,
    created_at          TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_students_regno (registration_number),
    UNIQUE KEY uk_students_email (email),
    KEY idx_students_department (department_id),
    KEY idx_students_name (first_name, last_name),
    KEY idx_students_active (is_active),
    CONSTRAINT fk_students_department FOREIGN KEY (department_id) REFERENCES departments (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- 4. courses
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS courses (
    id                  BIGINT       NOT NULL AUTO_INCREMENT,
    code                VARCHAR(20)  NOT NULL,
    title               VARCHAR(150) NOT NULL,
    description         VARCHAR(500) NULL,
    department_id       BIGINT       NOT NULL,
    credits             INT          NOT NULL,
    semester            INT          NOT NULL,
    academic_year       VARCHAR(9)   NOT NULL,
    capacity            INT          NOT NULL,
    seats_taken         INT          NOT NULL DEFAULT 0,
    enrollment_deadline DATE         NOT NULL,
    is_active           TINYINT(1)   NOT NULL DEFAULT 1,
    created_at          TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_courses_code (code),
    KEY idx_courses_department (department_id),
    KEY idx_courses_semester (semester),
    CONSTRAINT fk_courses_department FOREIGN KEY (department_id) REFERENCES departments (id),
    CONSTRAINT chk_courses_seats CHECK (seats_taken >= 0 AND seats_taken <= capacity)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- 5. enrollments
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS enrollments (
    id           BIGINT       NOT NULL AUTO_INCREMENT,
    student_id   BIGINT       NOT NULL,
    course_id    BIGINT       NOT NULL,
    status       VARCHAR(12)  NOT NULL DEFAULT 'PENDING',
    requested_at TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    decided_at   TIMESTAMP    NULL,
    decided_by   BIGINT       NULL,
    remarks      VARCHAR(500) NULL,
    updated_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_enrollments_student (student_id, status),
    KEY idx_enrollments_course (course_id, status),
    KEY idx_enrollments_status (status),
    CONSTRAINT fk_enrollments_student FOREIGN KEY (student_id) REFERENCES students (id),
    CONSTRAINT fk_enrollments_course  FOREIGN KEY (course_id)  REFERENCES courses (id),
    CONSTRAINT fk_enrollments_admin   FOREIGN KEY (decided_by) REFERENCES admins (id),
    CONSTRAINT chk_enrollments_status CHECK (status IN ('PENDING','APPROVED','REJECTED','CANCELLED'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- 6. announcements
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS announcements (
    id           BIGINT       NOT NULL AUTO_INCREMENT,
    title        VARCHAR(200) NOT NULL,
    message      TEXT         NOT NULL,
    publish_date DATE         NOT NULL,
    expiry_date  DATE         NULL,
    is_published TINYINT(1)   NOT NULL DEFAULT 1,
    created_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_announcements_pub (is_published, publish_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- OPTIONAL SAMPLE DATA (guarded: re-running never duplicates anything).
-- Skip this block if you want to start completely empty.
-- ---------------------------------------------------------------------
INSERT IGNORE INTO departments (code, name, description) VALUES
 ('CSE', 'Computer Science & Engineering', 'Software, data and computing programs'),
 ('ECE', 'Electronics & Communication Engineering', 'Electronics, communication and embedded systems'),
 ('ME',  'Mechanical Engineering', 'Design, thermal and manufacturing engineering'),
 ('CE',  'Civil Engineering', 'Structures, transportation and environment'),
 ('BBA', 'Business Administration', 'Management and entrepreneurship');

INSERT IGNORE INTO courses (code, title, description, department_id, credits, semester, academic_year, capacity, enrollment_deadline)
SELECT 'CSE101', 'Programming in Java', 'Core Java, OOP and collections', d.id, 4, 1, '2026-27', 60, '2027-03-31' FROM departments d WHERE d.code = 'CSE';
INSERT IGNORE INTO courses (code, title, description, department_id, credits, semester, academic_year, capacity, enrollment_deadline)
SELECT 'CSE102', 'Discrete Mathematics', 'Logic, sets, graphs and combinatorics', d.id, 3, 1, '2026-27', 60, '2027-03-31' FROM departments d WHERE d.code = 'CSE';
INSERT IGNORE INTO courses (code, title, description, department_id, credits, semester, academic_year, capacity, enrollment_deadline)
SELECT 'CSE301', 'Database Management Systems', 'Relational model, SQL and transactions', d.id, 4, 3, '2026-27', 50, '2027-03-31' FROM departments d WHERE d.code = 'CSE';
INSERT IGNORE INTO courses (code, title, description, department_id, credits, semester, academic_year, capacity, enrollment_deadline)
SELECT 'ECE101', 'Basic Electronics', 'Diodes, transistors and circuits', d.id, 4, 1, '2026-27', 60, '2027-03-31' FROM departments d WHERE d.code = 'ECE';
INSERT IGNORE INTO courses (code, title, description, department_id, credits, semester, academic_year, capacity, enrollment_deadline)
SELECT 'ME101', 'Engineering Mechanics', 'Statics and dynamics of particles and bodies', d.id, 3, 1, '2026-27', 60, '2027-03-31' FROM departments d WHERE d.code = 'ME';
INSERT IGNORE INTO courses (code, title, description, department_id, credits, semester, academic_year, capacity, enrollment_deadline)
SELECT 'BBA101', 'Principles of Management', 'Planning, organising, leading and control', d.id, 3, 1, '2026-27', 80, '2027-03-31' FROM departments d WHERE d.code = 'BBA';

INSERT INTO announcements (title, message, publish_date, expiry_date, is_published)
SELECT 'Welcome to the new Student Registration Portal',
       'Register an account, pick your courses for the semester and track approval status online. Enrollment closes on each course''s deadline.',
       CURDATE(), NULL, 1
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM announcements WHERE title = 'Welcome to the new Student Registration Portal');

-- ---------------------------------------------------------------------
-- ADMINISTRATOR ACCOUNT
-- The application creates the first administrator automatically on start-up
-- from application.properties (admin.initial.*). To create one manually
-- instead, run  com.college.registration.util.HashGenerator  in Eclipse
-- (Run As > Java Application), paste the printed BCrypt hash below and run:
--
--   INSERT INTO admins (username, full_name, email, password_hash)
--   VALUES ('admin', 'System Administrator', 'admin@abhyas.edu', '<PASTE_BCRYPT_HASH_HERE>');
-- ---------------------------------------------------------------------

-- =====================================================================
--  EXISTING students TABLE  -  READ BEFORE RUNNING THE APP ON OLD DATA
-- =====================================================================
-- If a students table already existed, the CREATE above did nothing and
-- your rows are untouched. The application maps these columns:
--
--   id (BIGINT PK AUTO_INCREMENT), registration_number, first_name,
--   last_name, email, phone, gender, date_of_birth, address,
--   department_id, program, current_semester, academic_year,
--   password_hash, is_active, created_at, updated_at
--
-- 1) List which of those columns are MISSING from your table (read-only):
--
--   SELECT x.col AS missing_column FROM (
--     SELECT 'registration_number' col UNION ALL SELECT 'first_name' UNION ALL SELECT 'last_name'
--     UNION ALL SELECT 'email' UNION ALL SELECT 'phone' UNION ALL SELECT 'gender'
--     UNION ALL SELECT 'date_of_birth' UNION ALL SELECT 'address' UNION ALL SELECT 'department_id'
--     UNION ALL SELECT 'program' UNION ALL SELECT 'current_semester' UNION ALL SELECT 'academic_year'
--     UNION ALL SELECT 'password_hash' UNION ALL SELECT 'is_active' UNION ALL SELECT 'created_at'
--     UNION ALL SELECT 'updated_at') x
--   LEFT JOIN information_schema.columns ic
--          ON ic.table_schema = 'student_db' AND ic.table_name = 'students' AND ic.column_name = x.col
--   WHERE ic.column_name IS NULL;
--
-- 2) Add ONLY what is missing, one statement at a time (additive, non-destructive).
--    New NOT NULL columns need a DEFAULT so existing rows stay valid:
--
--   ALTER TABLE students ADD COLUMN registration_number VARCHAR(30) NULL;
--   UPDATE students SET registration_number = CONCAT('LEG', LPAD(id, 6, '0')) WHERE registration_number IS NULL;
--   ALTER TABLE students ADD UNIQUE KEY uk_students_regno (registration_number);
--   ALTER TABLE students ADD COLUMN password_hash VARCHAR(100) NOT NULL DEFAULT '';
--   ALTER TABLE students ADD COLUMN is_active TINYINT(1) NOT NULL DEFAULT 1;
--   ALTER TABLE students ADD COLUMN current_semester INT NOT NULL DEFAULT 1;
--   ALTER TABLE students ADD COLUMN academic_year VARCHAR(9) NOT NULL DEFAULT '2026-27';
--   ALTER TABLE students ADD COLUMN program VARCHAR(120) NOT NULL DEFAULT '';
--   ALTER TABLE students ADD COLUMN department_id BIGINT NULL;   -- then map rows to a department
--   ALTER TABLE students ADD COLUMN created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP;
--   ALTER TABLE students ADD COLUMN updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP;
--
--    Legacy students keep password_hash = '' and therefore CANNOT log in until
--    an administrator resets them (a blank hash never matches any password).
--
-- 3) If your column NAMES differ (e.g. a single `name` column instead of
--    first_name/last_name) do NOT rename or drop anything: edit the @Column(name=...)
--    values in com.college.registration.entity.Student to match your table, or
--    add the new columns above and copy data with UPDATE statements.
--
-- 4) enrollments.student_id has a foreign key to students(id). If your existing
--    students.id is INT (not BIGINT) change student_id to INT in the enrollments
--    CREATE statement above before running it, so the key types match.
-- =====================================================================
