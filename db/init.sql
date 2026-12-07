CREATE DATABASE IF NOT EXISTS roombook_db;
USE roombook_db;

CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    role ENUM('admin', 'user') NOT NULL DEFAULT 'user',
    is_verified BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS equipments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(30) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    status ENUM('available', 'reserved', 'maintenance') NOT NULL DEFAULT 'available'
);

CREATE TABLE IF NOT EXISTS bookings (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    equipment_id INT NOT NULL,
    time_slot VARCHAR(50) NOT NULL,
    purpose VARCHAR(255) NOT NULL,
    status ENUM('active', 'cancelled') NOT NULL DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_bookings_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_bookings_equipment FOREIGN KEY (equipment_id) REFERENCES equipments(id) ON DELETE CASCADE
);

INSERT IGNORE INTO users (username, password_hash, full_name, role, is_verified) VALUES
('admin_lab', SHA2('AdminLab2026!', 256), 'Admin Laboratorium FIK', 'admin', TRUE),
('mhs_budi', SHA2('BudiVerified2026!', 256), 'Budi Santoso', 'user', TRUE);

INSERT IGNORE INTO equipments (code, name, category, status) VALUES
('FIK LAB-201', 'Laboratorium Rekayasa Perangkat Lunak', 'Lab Komputer', 'available'),
('FIK LAB-302', 'Laboratorium Jaringan & Cloud', 'Lab Komputer', 'available'),
('FIK LAB-401', 'Laboratorium Multimedia & IoT', 'Lab Khusus', 'reserved');

INSERT IGNORE INTO bookings (id, user_id, equipment_id, time_slot, purpose, status) VALUES
(1, 2, 3, '08:00 - 10:00', 'Praktikum Simulasi Awal', 'active');
