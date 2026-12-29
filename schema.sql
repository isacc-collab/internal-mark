-- Database Schema & Records for Student Internal Marks Portal
-- Includes Role-Based Access Control: Students, Staff, Administration
-- Supports JA4 Fingerprints, Bcrypt Passwords, and Subject Permissions

CREATE DATABASE IF NOT EXISTS student_marks_db;
USE student_marks_db;

-- 1. Table: admin_users
CREATE TABLE IF NOT EXISTS admin_users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    password VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Table: staff (Stores all faculty members with staff_number and password)
CREATE TABLE IF NOT EXISTS staff (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    staff_number VARCHAR(50) NOT NULL UNIQUE,
    staff_id VARCHAR(50) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    department VARCHAR(100) NOT NULL,
    password VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. Table: courses
CREATE TABLE IF NOT EXISTS courses (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(30) NOT NULL UNIQUE,
    name VARCHAR(150) NOT NULL,
    subject_key VARCHAR(50) NOT NULL UNIQUE,
    semester VARCHAR(20) DEFAULT 'III',
    credits INT DEFAULT 3
);

-- 4. Table: staff_permissions (Admin giving permission to staff for editing only their subjects)
CREATE TABLE IF NOT EXISTS staff_permissions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    staff_id VARCHAR(50) NOT NULL,
    subject_key VARCHAR(50) NOT NULL,
    assigned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_perm_staff FOREIGN KEY (staff_id) REFERENCES staff(staff_id) ON DELETE CASCADE,
    UNIQUE KEY uq_staff_subject (staff_id, subject_key)
);

-- 5. Table: students
CREATE TABLE IF NOT EXISTS students (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    register_number VARCHAR(50) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    password VARCHAR(255) NOT NULL,
    regulation VARCHAR(20) DEFAULT '2025',
    year VARCHAR(20) DEFAULT 'II Year',
    class_name VARCHAR(100) DEFAULT 'B.E. CSE - Cyber Security'
);

-- 6. Table: marks
CREATE TABLE IF NOT EXISTS marks (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    register_number VARCHAR(50) NOT NULL,
    internal_number INT NOT NULL,
    fcs INT DEFAULT 0,
    ds INT DEFAULT 0,
    os INT DEFAULT 0,
    dpco INT DEFAULT 0,
    mathematics INT DEFAULT 0,
    java_programming INT DEFAULT 0,
    drrm INT DEFAULT 0,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_student_marks FOREIGN KEY (register_number) 
        REFERENCES students(register_number) ON DELETE CASCADE,
    UNIQUE KEY uq_student_internal (register_number, internal_number)
);

-- 7. Table: security_fingerprints (JA4 TLS Fingerprints & Bot Telemetry)
CREATE TABLE IF NOT EXISTS security_fingerprints (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    fingerprint VARCHAR(100) NOT NULL UNIQUE,
    client_ip VARCHAR(50),
    user_agent TEXT,
    failed_attempts INT DEFAULT 0,
    is_bot BOOLEAN DEFAULT FALSE,
    last_seen TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Seed Administration
INSERT INTO admin_users (id, username, name, password)
VALUES (1, 'admin', 'Chief Administrator', '$2a$10$wT8K8U1h9C.07gC3c1gOYeK7F5m7PqjAkm0M3c8x9Y3X9c0m7v7rO') -- 'admin123'
ON DUPLICATE KEY UPDATE name = VALUES(name);

-- Seed Staff
INSERT INTO staff (id, staff_number, staff_id, name, department, password)
VALUES 
(1, 'STAFF01', 'STAFF01', 'Dr. K. Ramesh', 'B.E. CSE (Cyber Security)', '$2a$10$wT8K8U1h9C.07gC3c1gOYeK7F5m7PqjAkm0M3c8x9Y3X9c0m7v7rO'), -- 'staff123'
(2, 'STAFF02', 'STAFF02', 'Prof. M. Priya', 'B.E. Computer Science', '$2a$10$wT8K8U1h9C.07gC3c1gOYeK7F5m7PqjAkm0M3c8x9Y3X9c0m7v7rO'),
(3, 'STAFF03', 'STAFF03', 'Dr. S. Anand', 'Science & Humanities', '$2a$10$wT8K8U1h9C.07gC3c1gOYeK7F5m7PqjAkm0M3c8x9Y3X9c0m7v7rO')
ON DUPLICATE KEY UPDATE name = VALUES(name), password = VALUES(password);

-- Seed Courses
INSERT INTO courses (id, code, name, subject_key, semester, credits)
VALUES
(1, '25CSI32', 'Foundation of Cyber Security', 'fcs', 'III', 3),
(2, '25CSL32', 'Data Structures', 'ds', 'III', 4),
(3, '25CSI33', 'Operating Systems', 'os', 'III', 3),
(4, '25CSI34', 'Digital Principles and Computer Organization', 'dpco', 'III', 3),
(5, '25MAT32', 'Mathematics', 'mathematics', 'III', 4),
(6, '25CSL33', 'Java Programming', 'javaProgramming', 'III', 3),
(7, '25HS32', 'Disaster Risk Reduction and Management', 'drrm', 'III', 2)
ON DUPLICATE KEY UPDATE name = VALUES(name);

-- Seed Staff Subject Permissions (Only allowed subjects can be edited by staff)
INSERT INTO staff_permissions (staff_id, subject_key)
VALUES
('STAFF01', 'fcs'),
('STAFF01', 'os'),
('STAFF02', 'ds'),
('STAFF02', 'dpco'),
('STAFF03', 'mathematics')
ON DUPLICATE KEY UPDATE subject_key = VALUES(subject_key);

-- Seed Students
INSERT INTO students (id, register_number, name, password, regulation, year, class_name)
VALUES
(1, '732525CR024', 'ISACCRAINYSONJENOFER J', '$2a$10$wT8K8U1h9C.07gC3c1gOYeK7F5m7PqjAkm0M3c8x9Y3X9c0m7v7rO', '2025', 'II Year', 'B.E. CSE - Cyber Security'),
(2, '732525CR011', 'DINESH S', '$2a$10$wT8K8U1h9C.07gC3c1gOYeK7F5m7PqjAkm0M3c8x9Y3X9c0m7v7rO', '2025', 'II Year', 'B.E. CSE - Cyber Security'),
(3, '12345', 'Testing User', '$2a$10$wT8K8U1h9C.07gC3c1gOYeK7F5m7PqjAkm0M3c8x9Y3X9c0m7v7rO', '2024', '1st Year', 'IT')
ON DUPLICATE KEY UPDATE name = VALUES(name);

-- Seed Marks
DELETE FROM marks WHERE register_number IN ('732525CR011', '732525CR024', '12345');

INSERT INTO marks (register_number, internal_number, fcs, ds, os, dpco, mathematics, java_programming, drrm)
VALUES
('732525CR011', 1, 80, 75, 82, 86, 79, 91, 83),
('732525CR011', 2, 90, 95, 92, 96, 9, 91, 93),
('732525CR024', 1, 100, 95, 92, 96, 99, 91, 93),
('732525CR024', 2, 90, 95, 92, 96, 9, 91, 93),
('12345', 1, 78, 85, 74, 80, 68, 82, 90),
('12345', 2, 84, 88, 82, 86, 75, 91, 94);
