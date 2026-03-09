-- ============================================
-- UKM POLINELA WEB - Database Schema
-- ============================================
-- Dibuat untuk: Politeknik Negeri Lampung
-- Framework: Rust + Axum + MySQL
-- ============================================

-- Hapus database jika sudah ada (opsional, hati-hati!)
-- DROP DATABASE IF EXISTS ukm_polinela;

-- Buat database
CREATE DATABASE IF NOT EXISTS ukm_polinela2
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

-- Gunakan database
USE ukm_polinela2;

-- ============================================
-- TABLE: registrations (Pendaftaran Anggota)
-- ============================================
CREATE TABLE IF NOT EXISTS registrations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nama_lengkap VARCHAR(100) NOT NULL,
    nim VARCHAR(20) NOT NULL UNIQUE,
    program_studi VARCHAR(100) NOT NULL,
    semester VARCHAR(20) NOT NULL,
    olahraga ENUM('futsal', 'badminton', 'basket', 'tenis_meja', 'catur', 'volley') NOT NULL,
    whatsapp VARCHAR(20) NOT NULL,
    alasan TEXT NOT NULL,
    status ENUM('pending', 'approved', 'rejected') DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Indexes untuk performa
    INDEX idx_nim (nim),
    INDEX idx_olahraga (olahraga),
    INDEX idx_status (status),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- TABLE: admins (Login Administrator)
-- ============================================
CREATE TABLE IF NOT EXISTS admins (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    nama_lengkap VARCHAR(100) NOT NULL,
    email VARCHAR(100),
    role ENUM('superadmin', 'admin_prodi', 'staff') DEFAULT 'admin_prodi',
    is_active BOOLEAN DEFAULT TRUE,
    last_login TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_username (username),
    INDEX idx_role (role)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- TABLE: divisi (Cabang Olahraga)
-- ============================================
CREATE TABLE IF NOT EXISTS divisi (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nama_divisi VARCHAR(50) NOT NULL UNIQUE,
    nama_lengkap VARCHAR(100) NOT NULL,
    deskripsi TEXT,
    jadwal_latihan VARCHAR(100),
    logo_path VARCHAR(255),
    background_path VARCHAR(255),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_nama_divisi (nama_divisi)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- TABLE: pengurus (Struktur Organisasi)
-- ============================================
CREATE TABLE IF NOT EXISTS pengurus (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nama_lengkap VARCHAR(100) NOT NULL,
    nim VARCHAR(20),
    jabatan VARCHAR(100) NOT NULL,
    divisi_id INT NULL,
    program_studi VARCHAR(100),
    angkatan VARCHAR(10),
    foto_path VARCHAR(255),
    no_whatsapp VARCHAR(20),
    email VARCHAR(100),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (divisi_id) REFERENCES divisi(id) ON DELETE SET NULL,
    INDEX idx_jabatan (jabatan),
    INDEX idx_divisi (divisi_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- TABLE: prestasi (Pencapaian UKM)
-- ============================================
CREATE TABLE IF NOT EXISTS prestasi (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nama_kegiatan VARCHAR(200) NOT NULL,
    jenis ENUM('juara_1', 'juara_2', 'juara_3', 'peserta', 'lainnya') DEFAULT 'peserta',
    tingkat ENUM('kampus', 'provinsi', 'regional', 'nasional', 'internasional') DEFAULT 'kampus',
    tanggal DATE,
    tahun INT,
    divisi_id INT NULL,
    deskripsi TEXT,
    foto_path VARCHAR(255),
    sertifikat_path VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (divisi_id) REFERENCES divisi(id) ON DELETE SET NULL,
    INDEX idx_tahun (tahun),
    INDEX idx_jenis (jenis),
    INDEX idx_tingkat (tingkat)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- TABLE: galeri (Dokumentasi Kegiatan)
-- ============================================
CREATE TABLE IF NOT EXISTS galeri (
    id INT AUTO_INCREMENT PRIMARY KEY,
    judul VARCHAR(200) NOT NULL,
    deskripsi TEXT,
    foto_path VARCHAR(255) NOT NULL,
    thumbnail_path VARCHAR(255),
    divisi_id INT NULL,
    tanggal_kegiatan DATE,
    is_featured BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (divisi_id) REFERENCES divisi(id) ON DELETE SET NULL,
    INDEX idx_divisi (divisi_id),
    INDEX idx_featured (is_featured)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- TABLE: program_kegiatan
-- ============================================
CREATE TABLE IF NOT EXISTS program_kegiatan (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nama_program VARCHAR(200) NOT NULL,
    jenis ENUM('rutin', 'insidental', 'kompetisi', 'latihan', 'bonding') DEFAULT 'rutin',
    deskripsi TEXT,
    divisi_id INT NULL,
    tanggal_mulai DATE,
    tanggal_selesai DATE,
    status ENUM('planning', 'ongoing', 'completed', 'cancelled') DEFAULT 'planning',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (divisi_id) REFERENCES divisi(id) ON DELETE SET NULL,
    INDEX idx_jenis (jenis),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- INSERT DATA DUMMY (Opsional)
-- ============================================

-- Insert Divisi (6 Cabang Olahraga)
INSERT INTO divisi (nama_divisi, nama_lengkap, deskripsi, jadwal_latihan) VALUES
('futsal', 'Futsal', 'Tim futsal kompetitif dengan latihan rutin 3x seminggu', 'Senin, Rabu, Jumat'),
('badminton', 'Badminton', 'Komunitas bulutangkis Polinela', 'Selasa, Kamis'),
('basket', 'Basket', 'Tim basket Polinela', 'Sabtu, Minggu'),
('tenis_meja', 'Tenis Meja', 'Latihan kecepatan reaksi dan ketepatan', 'Rabu, Jumat'),
('catur', 'Catur', 'Olahraga otak untuk strategi dan logika', 'Kamis, Sabtu'),
('volley', 'Volley', 'Tim voli indoor Polinela', 'Senin, Kamis')
ON DUPLICATE KEY UPDATE nama_divisi=nama_divisi;

-- Insert Admin Default (username: admin, password: admin123)
-- Password hash menggunakan bcrypt dari "admin123"
INSERT INTO admins (username, password_hash, nama_lengkap, email, role) VALUES
('admin', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Administrator', 'admin@polinela.ac.id', 'superadmin')
ON DUPLICATE KEY UPDATE username=username;

-- Insert Pengurus Inti (Contoh)
INSERT INTO pengurus (nama_lengkap, nim, jabatan, program_studi, angkatan) VALUES
('Rizqy Agus Salim', '230501001', 'Ketua Umum', 'Manajemen Informatika', '2023'),
('Budi Santoso', '220501002', 'Wakil Ketua', 'Teknik Mesin', '2022'),
('Siti Aminah', '220501003', 'Sekretaris', 'Akuntansi', '2022'),
('Dewi Lestari', '220501004', 'Bendahara', 'Manajemen', '2022')
ON DUPLICATE KEY UPDATE nama_lengkap=nama_lengkap;

-- Insert Contoh Pendaftaran (Dummy Data)
INSERT INTO registrations (nama_lengkap, nim, program_studi, semester, olahraga, whatsapp, alasan, status) VALUES
('Ahmad Fauzi', '230501010', 'Teknik Informatika', 'Semester 4', 'futsal', '081234567890', 'Ingin mengembangkan skill futsal dan berkontribusi untuk UKM', 'pending'),
('Siti Nurhaliza', '230501011', 'Akuntansi', 'Semester 3', 'badminton', '081234567891', 'Hobi badminton sejak SMA, ingin lanjut berkompetisi', 'pending'),
('Doni Kurniawan', '230501012', 'Teknik Mesin', 'Semester 5', 'basket', '081234567892', 'Ingin belajar teamwork melalui basket', 'approved')
ON DUPLICATE KEY UPDATE nim=nim;

-- Insert Contoh Prestasi
INSERT INTO prestasi (nama_kegiatan, jenis, tingkat, tahun, divisi_id, deskripsi) VALUES
('Juara 1 Futsal POMDA 2024', 'juara_1', 'provinsi', 2024, 1, 'Tingkat Provinsi Lampung'),
('Juara 2 Badminton Antar Kampus', 'juara_2', 'regional', 2024, 2, 'Regional Sumatera'),
('Juara 3 Basket Championship', 'juara_3', 'nasional', 2024, 3, 'Tingkat Nasional')
ON DUPLICATE KEY UPDATE nama_kegiatan=nama_kegiatan;

-- ============================================
-- VIEW: Statistik Pendaftaran per Olahraga
-- ============================================
CREATE OR REPLACE VIEW v_statistik_pendaftaran AS
SELECT 
    olahraga,
    COUNT(*) as total,
    SUM(CASE WHEN status = 'pending' THEN 1 ELSE 0 END) as pending,
    SUM(CASE WHEN status = 'approved' THEN 1 ELSE 0 END) as approved,
    SUM(CASE WHEN status = 'rejected' THEN 1 ELSE 0 END) as rejected
FROM registrations
GROUP BY olahraga;

-- ============================================
-- VIEW: Pendaftaran Terbaru
-- ============================================
CREATE OR REPLACE VIEW v_pendaftaran_terbaru AS
SELECT 
    r.id,
    r.nama_lengkap,
    r.nim,
    r.program_studi,
    r.semester,
    r.olahraga,
    r.whatsapp,
    r.status,
    r.created_at
FROM registrations r
ORDER BY r.created_at DESC
LIMIT 50;

-- ============================================
-- TRIGGER: Auto update timestamp
-- ============================================
DELIMITER $$
CREATE TRIGGER trg_before_update_registrations
BEFORE UPDATE ON registrations
FOR EACH ROW
BEGIN
    SET NEW.updated_at = CURRENT_TIMESTAMP;
END$$
DELIMITER ;

-- ============================================
-- SELESAI
-- ============================================