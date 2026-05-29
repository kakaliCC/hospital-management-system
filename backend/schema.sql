-- ============================================================
-- Hospital Management System - MySQL Schema (3NF)
-- Compatible with MySQL 8.0+
-- ============================================================

USE hospital;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS audit_logs, billing, appointments, medical_records, diagnostics,
                     patient_auth, user_roles, roles, doctors, patients;
SET FOREIGN_KEY_CHECKS = 1;

-- ------------------------------------------------------------
-- 1. PATIENTS
-- ------------------------------------------------------------
CREATE TABLE patients (
  patient_id           INT AUTO_INCREMENT PRIMARY KEY,
  full_name            VARCHAR(120) NOT NULL,
  gender               ENUM('Male','Female','Other') NOT NULL,
  date_of_birth        DATE NOT NULL,
  age                  INT DEFAULT NULL,
  blood_group          ENUM('A+','A-','B+','B-','AB+','AB-','O+','O-') DEFAULT NULL,
  phone_number         VARCHAR(20) NOT NULL,
  email                VARCHAR(150) UNIQUE,
  emergency_contact    VARCHAR(20),
  address_line         VARCHAR(255),
  block_name           VARCHAR(80),
  road                 VARCHAR(120),
  post_office          VARCHAR(120),
  district             VARCHAR(120),
  state                VARCHAR(120),
  country              VARCHAR(80) DEFAULT 'India',
  zip_code             VARCHAR(15),
  aadhaar_id           VARCHAR(20) UNIQUE,
  marital_status       ENUM('Single','Married','Divorced','Widowed') DEFAULT 'Single',
  occupation           VARCHAR(120),
  registration_date    DATE DEFAULT (CURRENT_DATE),
  profile_photo_url    VARCHAR(255),
  is_deleted           TINYINT(1) DEFAULT 0,                  -- soft delete
  created_at           TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at           TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_patient_name (full_name),
  INDEX idx_patient_phone (phone_number),
  INDEX idx_patient_city (district, state)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 2. DOCTORS
-- ------------------------------------------------------------
CREATE TABLE doctors (
  doctor_id            INT AUTO_INCREMENT PRIMARY KEY,
  doctor_name          VARCHAR(120) NOT NULL,
  specialization       VARCHAR(120),
  phone                VARCHAR(20),
  email                VARCHAR(150) UNIQUE,
  department           VARCHAR(120),
  experience_years     INT DEFAULT 0,
  availability_status  ENUM('Available','On Leave','Busy') DEFAULT 'Available',
  is_deleted           TINYINT(1) DEFAULT 0,
  created_at           TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at           TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_doctor_dept (department),
  INDEX idx_doctor_spec (specialization)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 3. MEDICAL RECORDS  (Patient 1—N Records)
-- ------------------------------------------------------------
CREATE TABLE medical_records (
  record_id            INT AUTO_INCREMENT PRIMARY KEY,
  patient_id           INT NOT NULL,
  height_cm            DECIMAL(5,2),
  weight_kg            DECIMAL(5,2),
  allergies            TEXT,
  existing_diseases    TEXT,
  current_medications  TEXT,
  blood_pressure       VARCHAR(20),
  sugar_level          VARCHAR(20),
  diagnosis            TEXT,
  doctor_notes         TEXT,
  treatment_plan       TEXT,
  admission_date       DATE,
  discharge_date       DATE,
  is_deleted           TINYINT(1) DEFAULT 0,
  created_at           TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at           TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_mr_patient FOREIGN KEY (patient_id)
      REFERENCES patients(patient_id) ON DELETE CASCADE,
  INDEX idx_mr_patient (patient_id)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 4. APPOINTMENTS  (Patient N—1, Doctor N—1)
-- ------------------------------------------------------------
CREATE TABLE appointments (
  appointment_id       INT AUTO_INCREMENT PRIMARY KEY,
  patient_id           INT NOT NULL,
  doctor_id            INT NOT NULL,
  appointment_date     DATE NOT NULL,
  appointment_time     TIME NOT NULL,
  department           VARCHAR(120),
  status               ENUM('Pending','Completed','Cancelled') DEFAULT 'Pending',
  remarks              TEXT,
  is_deleted           TINYINT(1) DEFAULT 0,
  created_at           TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at           TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_ap_patient FOREIGN KEY (patient_id)
      REFERENCES patients(patient_id) ON DELETE CASCADE,
  CONSTRAINT fk_ap_doctor  FOREIGN KEY (doctor_id)
      REFERENCES doctors(doctor_id)  ON DELETE RESTRICT,
  INDEX idx_ap_date (appointment_date),
  INDEX idx_ap_status (status)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 5. DIAGNOSTICS  (Patient 1—N Diagnosis Records)
-- ------------------------------------------------------------
CREATE TABLE diagnostics (
  diagnosis_id         INT AUTO_INCREMENT PRIMARY KEY,
  patient_id           INT NOT NULL,
  doctor_id            INT NOT NULL,
  diagnosis_date       DATE NOT NULL,
  diagnosis_summary    VARCHAR(255) NOT NULL,
  symptoms             TEXT,
  treatment_plan       TEXT,
  notes                TEXT,
  status               ENUM('Open','Under Treatment','Resolved') DEFAULT 'Open',
  is_deleted           TINYINT(1) DEFAULT 0,
  created_at           TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at           TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_diag_patient FOREIGN KEY (patient_id)
      REFERENCES patients(patient_id) ON DELETE CASCADE,
  CONSTRAINT fk_diag_doctor FOREIGN KEY (doctor_id)
      REFERENCES doctors(doctor_id) ON DELETE RESTRICT,
  INDEX idx_diag_patient (patient_id),
  INDEX idx_diag_date (diagnosis_date),
  INDEX idx_diag_status (status)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 6. BILLING  (Patient 1—N Bills)
-- ------------------------------------------------------------
CREATE TABLE billing (
  bill_id              INT AUTO_INCREMENT PRIMARY KEY,
  patient_id           INT NOT NULL,
  consultation_fee     DECIMAL(10,2) DEFAULT 0,
  medicine_cost        DECIMAL(10,2) DEFAULT 0,
  diagnostic_charges   DECIMAL(10,2) DEFAULT 0,
  room_charges         DECIMAL(10,2) DEFAULT 0,
  total_amount         DECIMAL(10,2) GENERATED ALWAYS AS
      (consultation_fee + medicine_cost + diagnostic_charges + room_charges) STORED,
  payment_status       ENUM('Pending','Paid','Partial','Refunded') DEFAULT 'Pending',
  payment_method       ENUM('Cash','Card','UPI','NetBanking','Insurance') DEFAULT 'Cash',
  billing_date         DATE DEFAULT (CURRENT_DATE),
  is_deleted           TINYINT(1) DEFAULT 0,
  created_at           TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at           TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_bill_patient FOREIGN KEY (patient_id)
      REFERENCES patients(patient_id) ON DELETE CASCADE,
  INDEX idx_bill_status (payment_status),
  INDEX idx_bill_date (billing_date)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 7. BONUS: RBAC (roles + user_roles)
-- ------------------------------------------------------------
CREATE TABLE roles (
  role_id   INT AUTO_INCREMENT PRIMARY KEY,
  role_name ENUM('admin','doctor','nurse','receptionist','patient') UNIQUE NOT NULL
) ENGINE=InnoDB;

CREATE TABLE patient_auth (
  auth_id        INT AUTO_INCREMENT PRIMARY KEY,
  patient_id     INT NOT NULL UNIQUE,
  username       VARCHAR(80) UNIQUE NOT NULL,
  password_hash  VARCHAR(255) NOT NULL,        -- bcrypt/argon2 hash, never plaintext
  last_login     DATETIME,
  is_active      TINYINT(1) DEFAULT 1,
  created_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_auth_patient FOREIGN KEY (patient_id)
      REFERENCES patients(patient_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE user_roles (
  user_role_id INT AUTO_INCREMENT PRIMARY KEY,
  auth_id      INT NOT NULL,
  role_id      INT NOT NULL,
  UNIQUE KEY uq_user_role (auth_id, role_id),
  CONSTRAINT fk_ur_auth FOREIGN KEY (auth_id) REFERENCES patient_auth(auth_id) ON DELETE CASCADE,
  CONSTRAINT fk_ur_role FOREIGN KEY (role_id) REFERENCES roles(role_id)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 8. AUDIT LOGS
-- ------------------------------------------------------------
CREATE TABLE audit_logs (
  log_id      BIGINT AUTO_INCREMENT PRIMARY KEY,
  table_name  VARCHAR(80) NOT NULL,
  record_id   VARCHAR(40),
  action      ENUM('INSERT','UPDATE','DELETE','LOGIN','LOGOUT') NOT NULL,
  performed_by VARCHAR(120),
  ip_address  VARCHAR(45),
  details     JSON,
  created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_audit_table (table_name),
  INDEX idx_audit_date  (created_at)
) ENGINE=InnoDB;
