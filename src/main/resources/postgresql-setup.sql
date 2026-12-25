CREATE TABLE IF NOT EXISTS departments (
    id          BIGSERIAL NOT NULL,
    code        VARCHAR(20)  NOT NULL,
    name        VARCHAR(120) NOT NULL,
    description VARCHAR(500) NULL,
    is_active   BOOLEAN NOT NULL DEFAULT TRUE,
    created_at  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT uk_departments_code UNIQUE (code),
    CONSTRAINT uk_departments_name UNIQUE (name)
);

-- ---------------------------------------------------------------------
-- 2. admins
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS admins (
    id            BIGSERIAL NOT NULL,
    username      VARCHAR(50)  NOT NULL,
    full_name     VARCHAR(120) NOT NULL,
    email         VARCHAR(150) NOT NULL,
    password_hash VARCHAR(100) NOT NULL,
    is_active     BOOLEAN NOT NULL DEFAULT TRUE,
    created_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT uk_admins_username UNIQUE (username),
    CONSTRAINT uk_admins_email UNIQUE (email)
);

-- ---------------------------------------------------------------------
-- 3. students   (created ONLY if it does not already exist)
--    If you already have a students table it is left completely untouched;
--    see "EXISTING students TABLE" at the end of this file.
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS students (
    id                  BIGSERIAL NOT NULL,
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
    is_active           BOOLEAN NOT NULL DEFAULT TRUE,
    created_at          TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT uk_students_regno UNIQUE (registration_number),
    CONSTRAINT uk_students_email UNIQUE (email),
    CONSTRAINT fk_students_department FOREIGN KEY (department_id) REFERENCES departments (id)
);

-- ---------------------------------------------------------------------
-- 4. courses
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS courses (
    id                  BIGSERIAL NOT NULL,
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
    is_active           BOOLEAN NOT NULL DEFAULT TRUE,
    created_at          TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT uk_courses_code UNIQUE (code),
    CONSTRAINT fk_courses_department FOREIGN KEY (department_id) REFERENCES departments (id),
    CONSTRAINT chk_courses_seats CHECK (seats_taken >= 0 AND seats_taken <= capacity)
);

-- ---------------------------------------------------------------------
-- 5. enrollments
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS enrollments (
    id           BIGSERIAL NOT NULL,
    student_id   BIGINT       NOT NULL,
    course_id    BIGINT       NOT NULL,
    status       VARCHAR(12)  NOT NULL DEFAULT 'PENDING',
    requested_at TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    decided_at   TIMESTAMP    NULL,
    decided_by   BIGINT       NULL,
    remarks      VARCHAR(500) NULL,
    updated_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT fk_enrollments_student FOREIGN KEY (student_id) REFERENCES students (id),
    CONSTRAINT fk_enrollments_course  FOREIGN KEY (course_id)  REFERENCES courses (id),
    CONSTRAINT fk_enrollments_admin   FOREIGN KEY (decided_by) REFERENCES admins (id),
    CONSTRAINT chk_enrollments_status CHECK (status IN ('PENDING','APPROVED','REJECTED','CANCELLED'))
);

-- ---------------------------------------------------------------------
-- 6. announcements
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS announcements (
    id           BIGSERIAL NOT NULL,
    title        VARCHAR(200) NOT NULL,
    message      TEXT         NOT NULL,
    publish_date DATE         NOT NULL,
    expiry_date  DATE         NULL,
    is_published BOOLEAN NOT NULL DEFAULT TRUE,
    created_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
);

-- ---------------------------------------------------------------------
-- OPTIONAL SAMPLE DATA (guarded: re-running never duplicates anything).
-- Skip this block if you want to start completely empty.
-- ---------------------------------------------------------------------
INSERT INTO departments (code, name, description) VALUES
 ('CSE', 'Computer Science & Engineering', 'Software, data and computing programs'),
 ('ECE', 'Electronics & Communication Engineering', 'Electronics, communication and embedded systems'),
 ('ME',  'Mechanical Engineering', 'Design, thermal and manufacturing engineering'),
 ('CE',  'Civil Engineering', 'Structures, transportation and environment'),
 ('BBA', 'Business Administration', 'Management and entrepreneurship') ON CONFLICT DO NOTHING;

INSERT INTO courses (code, title, description, department_id, credits, semester, academic_year, capacity, enrollment_deadline)
SELECT 'CSE101', 'Programming in Java', 'Core Java, OOP and collections', d.id, 4, 1, '2026-27', 60, '2027-03-31' FROM departments d WHERE d.code = 'CSE' ON CONFLICT DO NOTHING;
INSERT INTO courses (code, title, description, department_id, credits, semester, academic_year, capacity, enrollment_deadline)
SELECT 'CSE102', 'Discrete Mathematics', 'Logic, sets, graphs and combinatorics', d.id, 3, 1, '2026-27', 60, '2027-03-31' FROM departments d WHERE d.code = 'CSE' ON CONFLICT DO NOTHING;
INSERT INTO courses (code, title, description, department_id, credits, semester, academic_year, capacity, enrollment_deadline)
SELECT 'CSE301', 'Database Management Systems', 'Relational model, SQL and transactions', d.id, 4, 3, '2026-27', 50, '2027-03-31' FROM departments d WHERE d.code = 'CSE' ON CONFLICT DO NOTHING;
INSERT INTO courses (code, title, description, department_id, credits, semester, academic_year, capacity, enrollment_deadline)
SELECT 'ECE101', 'Basic Electronics', 'Diodes, transistors and circuits', d.id, 4, 1, '2026-27', 60, '2027-03-31' FROM departments d WHERE d.code = 'ECE' ON CONFLICT DO NOTHING;
INSERT INTO courses (code, title, description, department_id, credits, semester, academic_year, capacity, enrollment_deadline)
SELECT 'ME101', 'Engineering Mechanics', 'Statics and dynamics of particles and bodies', d.id, 3, 1, '2026-27', 60, '2027-03-31' FROM departments d WHERE d.code = 'ME' ON CONFLICT DO NOTHING;
INSERT INTO courses (code, title, description, department_id, credits, semester, academic_year, capacity, enrollment_deadline)
SELECT 'BBA101', 'Principles of Management', 'Planning, organising, leading and control', d.id, 3, 1, '2026-27', 80, '2027-03-31' FROM departments d WHERE d.code = 'BBA' ON CONFLICT DO NOTHING;

INSERT INTO announcements (title, message, publish_date, expiry_date, is_published)
SELECT 'Welcome to the new Student Registration Portal',
       'Register an account, pick your courses for the semester and track approval status online. Enrollment closes on each course''s deadline.',
       CURRENT_DATE, NULL, TRUE
WHERE NOT EXISTS (SELECT 1 FROM announcements WHERE title = 'Welcome to the new Student Registration Portal');

