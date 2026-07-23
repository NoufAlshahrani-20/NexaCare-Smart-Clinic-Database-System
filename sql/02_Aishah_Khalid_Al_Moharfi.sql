-- =============================================================
-- NexaCare Smart Clinic Database System
-- Student: Aishah Khalid Al Moharfi
-- Student ID: S240038437
-- Responsibility: Doctors, receptionists, appointments, visits,
--                 JOIN and nested queries, UPDATE, and appointment trigger.
-- Execution order: Run this file SECOND, after Nouf's file.
-- =============================================================

USE nexacare_clinic_db;

-- =============================================================
-- PART A: DOCTOR, RECEPTIONIST, APPOINTMENT, AND VISIT TABLES
-- =============================================================

CREATE TABLE Doctor (
    doctor_id         INT PRIMARY KEY,
    specialty_id      INT NOT NULL,
    license_number    VARCHAR(30) NOT NULL UNIQUE,
    consultation_fee  DECIMAL(8,2) NOT NULL CHECK (consultation_fee >= 0),
    years_experience  TINYINT UNSIGNED NOT NULL,
    CONSTRAINT fk_doctor_employee
        FOREIGN KEY (doctor_id) REFERENCES Employee(employee_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_doctor_specialty
        FOREIGN KEY (specialty_id) REFERENCES Specialty(specialty_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Receptionist (
    receptionist_id INT PRIMARY KEY,
    shift_name      ENUM('Morning','Evening','Rotating') NOT NULL,
    desk_number     VARCHAR(10) NOT NULL UNIQUE,
    CONSTRAINT fk_receptionist_employee
        FOREIGN KEY (receptionist_id) REFERENCES Employee(employee_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Appointment (
    appointment_id       INT PRIMARY KEY,
    patient_id           INT NOT NULL,
    doctor_id            INT NOT NULL,
    booked_by            INT NOT NULL,
    appointment_datetime DATETIME NOT NULL,
    reason                VARCHAR(250) NOT NULL,
    status                ENUM('Scheduled','Confirmed','Completed','Cancelled','No Show')
                          NOT NULL DEFAULT 'Scheduled',
    created_at            TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_doctor_slot UNIQUE (doctor_id, appointment_datetime),
    CONSTRAINT uq_patient_slot UNIQUE (patient_id, appointment_datetime),
    CONSTRAINT fk_appointment_patient
        FOREIGN KEY (patient_id) REFERENCES Patient(patient_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_appointment_doctor
        FOREIGN KEY (doctor_id) REFERENCES Doctor(doctor_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_appointment_receptionist
        FOREIGN KEY (booked_by) REFERENCES Receptionist(receptionist_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Visit (
    visit_id          INT PRIMARY KEY,
    appointment_id    INT NOT NULL UNIQUE,
    vital_signs       VARCHAR(180),
    diagnosis_summary VARCHAR(250) NOT NULL,
    clinical_notes    TEXT,
    follow_up_date    DATE,
    CONSTRAINT fk_visit_appointment
        FOREIGN KEY (appointment_id) REFERENCES Appointment(appointment_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE INDEX idx_appointment_status_date
    ON Appointment(status, appointment_datetime);

-- =============================================================
-- PART B: DATA POPULATION
-- =============================================================

INSERT INTO Doctor
(doctor_id, specialty_id, license_number, consultation_fee, years_experience)
VALUES
(6,  1, 'SCFHS-D-41001', 150.00, 15),
(7,  2, 'SCFHS-D-41002', 180.00, 11),
(8,  3, 'SCFHS-D-41003', 200.00, 18),
(9,  4, 'SCFHS-D-41004', 190.00, 10),
(10, 5, 'SCFHS-D-41005', 220.00, 14);

INSERT INTO Receptionist
(receptionist_id, shift_name, desk_number)
VALUES
(11, 'Morning',  'D-01'),
(12, 'Evening',  'D-02'),
(13, 'Rotating', 'D-03'),
(14, 'Morning',  'D-04'),
(15, 'Evening',  'D-05');

INSERT INTO Appointment
(appointment_id, patient_id, doctor_id, booked_by,
 appointment_datetime, reason, status)
VALUES
(1001, 1, 6,  11, '2026-06-15 09:00:00', 'Persistent headache and fatigue',         'Completed'),
(1002, 2, 7,  12, '2026-06-16 10:30:00', 'Child fever and sore throat consultation', 'Completed'),
(1003, 3, 8,  13, '2026-06-17 11:15:00', 'Recurring skin rash and itching',          'Completed'),
(1004, 4, 9,  14, '2026-06-18 13:00:00', 'Stomach discomfort and reflux symptoms',   'Completed'),
(1005, 5, 10, 15, '2026-06-19 15:30:00', 'Routine women health examination',         'Completed'),
(1006, 1, 9,  11, '2026-08-05 12:00:00', 'Follow-up review for persistent fatigue',  'Scheduled');

INSERT INTO Visit
(visit_id, appointment_id, vital_signs, diagnosis_summary,
 clinical_notes, follow_up_date)
VALUES
(2001, 1001, 'BP 118/76; Temp 36.8 C; Pulse 74', 'Tension-type headache',
 'Hydration, rest, and simple analgesic were recommended.', '2026-07-15'),
(2002, 1002, 'Temp 38.1 C; Weight 24 kg', 'Acute bacterial tonsillitis',
 'Antibiotic therapy was prescribed with hydration advice.', '2026-06-23'),
(2003, 1003, 'BP 110/70; Temp 36.7 C', 'Allergic contact dermatitis',
 'Avoid suspected irritants and use topical treatment.', '2026-07-01'),
(2004, 1004, 'BP 126/82; Temp 36.9 C; Pulse 80', 'Gastroesophageal reflux disease',
 'Dietary modification and acid-suppression therapy advised.', '2026-07-02'),
(2005, 1005, 'BP 120/78; Temp 36.6 C', 'Routine gynecological assessment',
 'No urgent findings; routine follow-up recommended.', '2027-06-19');

-- =============================================================
-- PART C: AISHAH SQL OPERATIONS
-- =============================================================

-- Q1: JOIN completed appointments with patient, doctor, and specialty.
-- Purpose: Display complete appointment details from related tables.
SELECT a.appointment_id,
       a.appointment_datetime,
       CONCAT(pp.first_name, ' ', pp.last_name) AS patient_name,
       CONCAT(dp.first_name, ' ', dp.last_name) AS doctor_name,
       s.specialty_name,
       a.status
FROM Appointment a
JOIN Patient p   ON p.patient_id = a.patient_id
JOIN Person pp   ON pp.person_id = p.patient_id
JOIN Doctor d    ON d.doctor_id = a.doctor_id
JOIN Person dp   ON dp.person_id = d.doctor_id
JOIN Specialty s ON s.specialty_id = d.specialty_id
WHERE a.status = 'Completed'
ORDER BY a.appointment_datetime;

-- Q2: Nested query for doctors with above-average consultation fees.
-- Purpose: Identify doctors whose fees exceed the overall doctor average.
SELECT d.doctor_id,
       CONCAT(p.first_name, ' ', p.last_name) AS doctor_name,
       d.consultation_fee
FROM Doctor d
JOIN Person p ON p.person_id = d.doctor_id
WHERE d.consultation_fee >
      (SELECT AVG(consultation_fee) FROM Doctor)
ORDER BY d.consultation_fee DESC;

-- Q3: UPDATE the scheduled follow-up appointment.
-- Purpose: Change appointment 1006 from Scheduled to Confirmed.
UPDATE Appointment
SET status = 'Confirmed'
WHERE appointment_id = 1006;

SELECT appointment_id, appointment_datetime, status
FROM Appointment
WHERE appointment_id = 1006;

-- =============================================================
-- PART D: APPOINTMENT VALIDATION TRIGGER
-- =============================================================

DELIMITER $$
CREATE TRIGGER trg_validate_new_appointment
BEFORE INSERT ON Appointment
FOR EACH ROW
BEGIN
    DECLARE conflicting_slots INT DEFAULT 0;

    IF NEW.appointment_datetime <= NOW() THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT =
            'Appointment date and time must be in the future.';
    END IF;

    SELECT COUNT(*)
      INTO conflicting_slots
      FROM Appointment
     WHERE doctor_id = NEW.doctor_id
       AND appointment_datetime = NEW.appointment_datetime
       AND status IN ('Scheduled', 'Confirmed');

    IF conflicting_slots > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT =
            'The selected doctor is already booked for this time slot.';
    END IF;
END$$
DELIMITER ;

-- Optional trigger test. Run each statement separately for screenshots.
-- Successful future appointment:
-- INSERT INTO Appointment
-- (appointment_id, patient_id, doctor_id, booked_by,
--  appointment_datetime, reason, status)
-- VALUES
-- (1100, 2, 6, 11, DATE_ADD(NOW(), INTERVAL 2 DAY),
--  'Trigger success test', 'Scheduled');

-- Conflicting appointment; it should be rejected:
-- INSERT INTO Appointment
-- (appointment_id, patient_id, doctor_id, booked_by,
--  appointment_datetime, reason, status)
-- SELECT 1101, 3, doctor_id, 12, appointment_datetime,
--        'Trigger conflict test', 'Scheduled'
-- FROM Appointment
-- WHERE appointment_id = 1100;

-- Verification statements for screenshots.
SELECT * FROM Doctor ORDER BY doctor_id;
SELECT * FROM Receptionist ORDER BY receptionist_id;
SELECT * FROM Appointment ORDER BY appointment_id;
SELECT * FROM Visit ORDER BY visit_id;
SHOW TRIGGERS LIKE 'Appointment';
