-- ==============================================================================
-- College Event and Workshop Management System - MySQL 8+ Relational Schema
-- ==============================================================================
CREATE DATABASE IF NOT EXISTS college_event_portal
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE college_event_portal;

-- 1. Base Users Table (Inheritance JOINED strategy root)
CREATE TABLE IF NOT EXISTS users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(120) NOT NULL,
    email VARCHAR(160) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('STUDENT', 'ADMIN') NOT NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_users_email (email),
    INDEX idx_users_role (role)
) ENGINE=InnoDB;

-- 2. Students Table (extends Users)
CREATE TABLE IF NOT EXISTS students (
    id BIGINT PRIMARY KEY,
    usn VARCHAR(20) NOT NULL UNIQUE,
    department VARCHAR(80) NOT NULL,
    semester INT NOT NULL,
    phone_number VARCHAR(20) NOT NULL,
    bio VARCHAR(500) NULL,
    CONSTRAINT fk_student_user FOREIGN KEY (id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_students_usn (usn),
    INDEX idx_students_dept_sem (department, semester)
) ENGINE=InnoDB;

-- 3. Admins Table (extends Users)
CREATE TABLE IF NOT EXISTS admins (
    id BIGINT PRIMARY KEY,
    admin_code VARCHAR(40) NOT NULL UNIQUE,
    designation VARCHAR(100) NOT NULL,
    last_login_at DATETIME NULL,
    CONSTRAINT fk_admin_user FOREIGN KEY (id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_admins_code (admin_code)
) ENGINE=InnoDB;

-- 4. Events Table (Base Event entity with JOINED inheritance for Workshops)
CREATE TABLE IF NOT EXISTS events (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(180) NOT NULL,
    description TEXT NOT NULL,
    category ENUM(
        'TECHNICAL_EVENTS',
        'WORKSHOPS',
        'SEMINARS',
        'CULTURAL_EVENTS',
        'SPORTS_EVENTS',
        'HACKATHONS',
        'COMPETITIONS',
        'GUEST_LECTURES'
    ) NOT NULL,
    image_url VARCHAR(255) NOT NULL,
    event_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    venue VARCHAR(160) NOT NULL,
    organizer_name VARCHAR(140) NOT NULL,
    registration_deadline DATETIME NOT NULL,
    max_participants INT NOT NULL,
    available_seats INT NOT NULL,
    eligibility VARCHAR(255) NOT NULL,
    contact_info VARCHAR(200) NOT NULL,
    status ENUM('DRAFT', 'PUBLISHED', 'CANCELLED') NOT NULL DEFAULT 'PUBLISHED',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_events_status_date (status, event_date),
    INDEX idx_events_category (category)
) ENGINE=InnoDB;

-- 5. Workshops Table (extends Events)
CREATE TABLE IF NOT EXISTS workshops (
    id BIGINT PRIMARY KEY,
    instructor_name VARCHAR(140) NOT NULL,
    prerequisites VARCHAR(300) NOT NULL,
    skill_level VARCHAR(50) NOT NULL,
    kit_provided BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_workshop_event FOREIGN KEY (id) REFERENCES events(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 6. Registrations Table
CREATE TABLE IF NOT EXISTS registrations (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    registration_code VARCHAR(32) NOT NULL UNIQUE,
    student_id BIGINT NOT NULL,
    event_id BIGINT NOT NULL,
    registered_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status ENUM('CONFIRMED', 'CANCELLED') NOT NULL DEFAULT 'CONFIRMED',
    CONSTRAINT fk_reg_student FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
    CONSTRAINT fk_reg_event FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE,
    CONSTRAINT uk_student_event_reg UNIQUE (student_id, event_id),
    INDEX idx_reg_event (event_id),
    INDEX idx_reg_student (student_id)
) ENGINE=InnoDB;

-- 7. Attendance Table
CREATE TABLE IF NOT EXISTS attendance (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    registration_id BIGINT NOT NULL UNIQUE,
    status ENUM('PENDING', 'PRESENT', 'ABSENT') NOT NULL DEFAULT 'PENDING',
    marked_at DATETIME NULL,
    remarks VARCHAR(255) NULL,
    CONSTRAINT fk_att_registration FOREIGN KEY (registration_id) REFERENCES registrations(id) ON DELETE CASCADE,
    INDEX idx_att_status (status)
) ENGINE=InnoDB;

-- 8. Certificates Table
CREATE TABLE IF NOT EXISTS certificates (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    certificate_code VARCHAR(40) NOT NULL UNIQUE,
    registration_id BIGINT NOT NULL UNIQUE,
    issued_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    file_path VARCHAR(255) NOT NULL,
    revoked BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_cert_registration FOREIGN KEY (registration_id) REFERENCES registrations(id) ON DELETE CASCADE,
    INDEX idx_cert_code (certificate_code)
) ENGINE=InnoDB;

-- 9. Event Schedules Table
CREATE TABLE IF NOT EXISTS event_schedules (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    event_id BIGINT NOT NULL,
    schedule_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    venue VARCHAR(160) NOT NULL,
    session_title VARCHAR(180) NOT NULL,
    notes VARCHAR(400) NULL,
    CONSTRAINT fk_sched_event FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE,
    INDEX idx_sched_date_venue (schedule_date, venue)
) ENGINE=InnoDB;

-- 10. Announcements Table
CREATE TABLE IF NOT EXISTS announcements (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(180) NOT NULL,
    message TEXT NOT NULL,
    announcement_type ENUM(
        'NEW_EVENT',
        'REGISTRATION_DEADLINE',
        'EVENT_CANCELLATION',
        'SCHEDULE_CHANGE',
        'WORKSHOP_UPDATE'
    ) NOT NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    published_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_ann_active_date (active, published_at)
) ENGINE=InnoDB;

-- 11. Contact Messages Table
CREATE TABLE IF NOT EXISTS contact_messages (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    sender_name VARCHAR(120) NOT NULL,
    sender_email VARCHAR(160) NOT NULL,
    subject VARCHAR(180) NOT NULL,
    message TEXT NOT NULL,
    submitted_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;
