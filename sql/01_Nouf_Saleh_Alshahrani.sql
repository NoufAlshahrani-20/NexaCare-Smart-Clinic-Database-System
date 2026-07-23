-- =============================================================
-- NexaCare Smart Clinic Database System
-- Student: Nouf Saleh Alshahrani
-- Student ID: S240025732
-- Responsibility: Database creation, core entities, patient data,
--                 employee data, specialties, and core SELECT queries.
-- Execution order: Run this file FIRST.
-- MySQL version: 8.0+
-- =============================================================

DROP DATABASE IF EXISTS nexacare_clinic_db;
CREATE DATABASE nexacare_clinic_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;
USE nexacare_clinic_db;

-- =============================================================
-- PART A: CORE TABLES
-- =============================================================

CREATE TABLE Person (
    person_id        INT PRIMARY KEY,
    first_name       VARCHAR(50) NOT NULL,
    last_name        VARCHAR(50) NOT NULL,
    gender           ENUM('Female','Male') NOT NULL,
    date_of_birth    DATE NOT NULL,
    phone            VARCHAR(20) NOT NULL UNIQUE,
    email            VARCHAR(120) NOT NULL UNIQUE,
    address_line     VARCHAR(180),
    city             VARCHAR(60) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Patient (
    patient_id              INT PRIMARY KEY,
    medical_record_no       VARCHAR(20) NOT NULL UNIQUE,
    blood_group             ENUM('A+','A-','B+','B-','AB+','AB-','O+','O-'),
    emergency_contact_name  VARCHAR(100) NOT NULL,
    emergency_contact_phone VARCHAR(20) NOT NULL,
    registration_date       DATE NOT NULL,
    insurance_provider      VARCHAR(100),
    insurance_policy_no     VARCHAR(40) UNIQUE,
    CONSTRAINT fk_patient_person
        FOREIGN KEY (patient_id) REFERENCES Person(person_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Employee (
    employee_id       INT PRIMARY KEY,
    hire_date         DATE NOT NULL,
    salary            DECIMAL(10,2) NOT NULL CHECK (salary > 0),
    employment_status ENUM('Active','On Leave','Inactive')
                      NOT NULL DEFAULT 'Active',
    CONSTRAINT fk_employee_person
        FOREIGN KEY (employee_id) REFERENCES Person(person_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Specialty (
    specialty_id   INT PRIMARY KEY,
    specialty_name VARCHAR(100) NOT NULL UNIQUE,
    floor_no       TINYINT NOT NULL CHECK (floor_no BETWEEN 1 AND 10),
    room_number    VARCHAR(10) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- =============================================================
-- PART B: CORE DATA POPULATION
-- =============================================================

INSERT INTO Person
(person_id, first_name, last_name, gender, date_of_birth,
 phone, email, address_line, city)
VALUES
(1,  'Sarah',  'Alharbi',    'Female', '1994-03-12', '0501000001', 'sarah.alharbi@nexacare.test',   'Al Olaya District',    'Riyadh'),
(2,  'Reem',   'Alqahtani',  'Female', '1988-09-25', '0501000002', 'reem.alqahtani@nexacare.test', 'Al Malqa District',    'Riyadh'),
(3,  'Huda',   'Almutairi',  'Female', '2001-01-18', '0501000003', 'huda.almutairi@nexacare.test', 'Al Yasmin District',   'Riyadh'),
(4,  'Layan',  'Alshahrani', 'Female', '1997-06-06', '0501000004', 'layan.alshahrani@nexacare.test','Al Rawdah District',  'Riyadh'),
(5,  'Maha',   'Alghamdi',   'Female', '1982-11-30', '0501000005', 'maha.alghamdi@nexacare.test',  'Al Narjis District',   'Riyadh'),
(6,  'Omar',   'Alotaibi',   'Male',   '1980-02-14', '0502000001', 'omar.alotaibi@nexacare.test',  'Al Sahafah District',  'Riyadh'),
(7,  'Lina',   'Alzahrani',  'Female', '1985-05-21', '0502000002', 'lina.alzahrani@nexacare.test', 'Al Qirawan District',  'Riyadh'),
(8,  'Faisal', 'Alharbi',    'Male',   '1978-08-09', '0502000003', 'faisal.alharbi@nexacare.test', 'Al Wurud District',    'Riyadh'),
(9,  'Nora',   'Alqahtani',  'Female', '1987-12-03', '0502000004', 'nora.alqahtani@nexacare.test', 'Al Rabwah District',   'Riyadh'),
(10, 'Khalid', 'Alshehri',   'Male',   '1983-04-17', '0502000005', 'khalid.alshehri@nexacare.test','Al Hamra District',    'Riyadh'),
(11, 'Rawan',  'Alsubaie',   'Female', '1995-07-11', '0503000001', 'rawan.alsubaie@nexacare.test', 'Al Nakheel District',  'Riyadh'),
(12, 'Hessa',  'Alenezi',    'Female', '1992-10-22', '0503000002', 'hessa.alenezi@nexacare.test',  'Al Mursalat District', 'Riyadh'),
(13, 'Noura',  'Aldossari',  'Female', '1998-02-02', '0503000003', 'noura.aldossari@nexacare.test','Al Manar District',    'Riyadh'),
(14, 'Abeer',  'Alshammari', 'Female', '1990-09-13', '0503000004', 'abeer.alshammari@nexacare.test','Al Khaleej District','Riyadh'),
(15, 'Manal',  'Alotaibi',   'Female', '1996-12-28', '0503000005', 'manal.alotaibi@nexacare.test', 'Al Andalus District',  'Riyadh');

INSERT INTO Patient
(patient_id, medical_record_no, blood_group, emergency_contact_name,
 emergency_contact_phone, registration_date, insurance_provider,
 insurance_policy_no)
VALUES
(1, 'MRN-26001', 'O+',  'Ahmed Alharbi',    '0551000001', '2026-01-10', 'Bupa Arabia',    'BUPA-90101'),
(2, 'MRN-26002', 'A+',  'Khalid Alqahtani', '0551000002', '2026-01-18', 'Tawuniya',       'TAW-90102'),
(3, 'MRN-26003', 'B+',  'Mona Almutairi',   '0551000003', '2026-02-02', NULL,             NULL),
(4, 'MRN-26004', 'AB+', 'Saleh Alshahrani', '0551000004', '2026-02-16', 'MedGulf',        'MED-90104'),
(5, 'MRN-26005', 'O-',  'Ali Alghamdi',     '0551000005', '2026-03-03', 'Arabian Shield', 'ASH-90105');

INSERT INTO Employee
(employee_id, hire_date, salary, employment_status)
VALUES
(6,  '2021-02-01', 22000.00, 'Active'),
(7,  '2022-05-15', 21000.00, 'Active'),
(8,  '2019-09-10', 25000.00, 'Active'),
(9,  '2023-01-08', 20500.00, 'Active'),
(10, '2020-11-20', 23000.00, 'Active'),
(11, '2024-01-07',  6500.00, 'Active'),
(12, '2024-03-10',  6400.00, 'Active'),
(13, '2025-02-02',  6200.00, 'Active'),
(14, '2023-08-14',  6800.00, 'Active'),
(15, '2025-05-01',  6100.00, 'Active');

INSERT INTO Specialty
(specialty_id, specialty_name, floor_no, room_number)
VALUES
(1, 'General Medicine',          1, '101'),
(2, 'Pediatrics',                2, '204'),
(3, 'Dermatology',               2, '208'),
(4, 'Internal Medicine',         3, '305'),
(5, 'Obstetrics and Gynecology', 3, '309');

-- =============================================================
-- PART C: NOUF SQL OPERATIONS
-- =============================================================

-- Q1: SELECT insured patients.
-- Purpose: Retrieve patients who have insurance information.
SELECT p.medical_record_no,
       CONCAT(pr.first_name, ' ', pr.last_name) AS patient_name,
       p.insurance_provider,
       p.insurance_policy_no
FROM Patient p
JOIN Person pr ON pr.person_id = p.patient_id
WHERE p.insurance_provider IS NOT NULL
ORDER BY patient_name;

-- Q2: Aggregate employees by employment status.
-- Purpose: Count employees and calculate total salary by status.
SELECT employment_status,
       COUNT(*) AS employee_count,
       SUM(salary) AS total_salary
FROM Employee
GROUP BY employment_status;

-- Verification statements for screenshots.
SHOW TABLES;
SELECT * FROM Person ORDER BY person_id;
SELECT * FROM Patient ORDER BY patient_id;
SELECT * FROM Employee ORDER BY employee_id;
SELECT * FROM Specialty ORDER BY specialty_id;
