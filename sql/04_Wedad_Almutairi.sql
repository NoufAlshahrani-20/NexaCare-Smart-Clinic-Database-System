-- =============================================================
-- NexaCare Smart Clinic Database System
-- Student: Wedad Almutairi
-- Student ID: S240068077
-- Responsibility: Invoices, payments, billing reports, aggregate queries,
--                 VIEW, payment trigger, and final verification.
-- Execution order: Run this file FOURTH, after Amal's file.
-- =============================================================

USE nexacare_clinic_db;

-- =============================================================
-- PART A: BILLING TABLES
-- =============================================================

CREATE TABLE Invoice (
    invoice_id       INT PRIMARY KEY,
    visit_id         INT NOT NULL UNIQUE,
    issued_at        DATETIME NOT NULL,
    subtotal         DECIMAL(10,2) NOT NULL CHECK (subtotal >= 0),
    discount_amount  DECIMAL(10,2) NOT NULL DEFAULT 0
                     CHECK (discount_amount >= 0),
    tax_amount       DECIMAL(10,2) NOT NULL DEFAULT 0
                     CHECK (tax_amount >= 0),
    total_amount     DECIMAL(10,2)
        GENERATED ALWAYS AS
        (subtotal - discount_amount + tax_amount) STORED,
    payment_status   ENUM('Unpaid','Partially Paid','Paid')
                     NOT NULL DEFAULT 'Unpaid',
    CONSTRAINT fk_invoice_visit
        FOREIGN KEY (visit_id) REFERENCES Visit(visit_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Payment (
    payment_id       INT PRIMARY KEY,
    invoice_id       INT NOT NULL,
    received_by      INT NOT NULL,
    payment_date     DATETIME NOT NULL,
    amount           DECIMAL(10,2) NOT NULL CHECK (amount > 0),
    payment_method   ENUM('Cash','Mada','Credit Card','Bank Transfer','Insurance') NOT NULL,
    reference_number VARCHAR(50) UNIQUE,
    CONSTRAINT fk_payment_invoice
        FOREIGN KEY (invoice_id) REFERENCES Invoice(invoice_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_payment_receptionist
        FOREIGN KEY (received_by) REFERENCES Receptionist(receptionist_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE INDEX idx_payment_invoice_date
    ON Payment(invoice_id, payment_date);

-- =============================================================
-- PART B: BILLING DATA POPULATION
-- =============================================================

INSERT INTO Invoice
(invoice_id, visit_id, issued_at, subtotal,
 discount_amount, tax_amount, payment_status)
VALUES
(4001, 2001, '2026-06-15 09:45:00', 180.00,  0.00, 27.00, 'Paid'),
(4002, 2002, '2026-06-16 11:15:00', 250.00, 25.00, 33.75, 'Partially Paid'),
(4003, 2003, '2026-06-17 12:00:00', 150.00,  0.00, 22.50, 'Paid'),
(4004, 2004, '2026-06-18 13:55:00', 300.00,  0.00, 45.00, 'Unpaid'),
(4005, 2005, '2026-06-19 16:20:00', 220.00, 10.00, 31.50, 'Paid');

INSERT INTO Payment
(payment_id, invoice_id, received_by, payment_date,
 amount, payment_method, reference_number)
VALUES
(5001, 4001, 11, '2026-06-15 09:50:00', 207.00, 'Credit Card',   'CC-20260615-01'),
(5002, 4002, 12, '2026-06-16 11:20:00', 100.00, 'Cash',          'CASH-20260616-01'),
(5003, 4003, 13, '2026-06-17 12:05:00', 172.50, 'Mada',          'MADA-20260617-01'),
(5004, 4005, 14, '2026-06-19 16:25:00', 115.75, 'Cash',          'CASH-20260619-01'),
(5005, 4005, 15, '2026-06-20 09:10:00', 115.75, 'Bank Transfer', 'BANK-20260620-01');

-- =============================================================
-- PART C: WEDAD SQL OPERATIONS
-- =============================================================

-- Q1: Multi-table JOIN for invoice and payment summary.
-- Purpose: Show total, paid amount, and remaining balance per invoice.
SELECT i.invoice_id,
       CONCAT(pp.first_name, ' ', pp.last_name) AS patient_name,
       i.total_amount,
       COALESCE(SUM(pay.amount), 0) AS amount_paid,
       i.total_amount - COALESCE(SUM(pay.amount), 0) AS balance_due,
       i.payment_status
FROM Invoice i
JOIN Visit v       ON v.visit_id = i.visit_id
JOIN Appointment a ON a.appointment_id = v.appointment_id
JOIN Person pp     ON pp.person_id = a.patient_id
LEFT JOIN Payment pay ON pay.invoice_id = i.invoice_id
GROUP BY i.invoice_id,
         pp.first_name,
         pp.last_name,
         i.total_amount,
         i.payment_status
ORDER BY i.invoice_id;

-- Q2: Nested query for invoices above the average total.
-- Purpose: Retrieve higher-than-average invoices and their patients.
SELECT CONCAT(pr.first_name, ' ', pr.last_name) AS patient_name,
       i.invoice_id,
       i.total_amount
FROM Invoice i
JOIN Visit v       ON v.visit_id = i.visit_id
JOIN Appointment a ON a.appointment_id = v.appointment_id
JOIN Person pr     ON pr.person_id = a.patient_id
WHERE i.total_amount >
      (SELECT AVG(total_amount) FROM Invoice)
ORDER BY i.total_amount DESC;

-- Q3: GROUP BY billed revenue and visit count by specialty.
-- Purpose: Support management comparison of clinic specialties.
SELECT s.specialty_name,
       COUNT(DISTINCT v.visit_id) AS total_visits,
       SUM(i.total_amount) AS billed_revenue
FROM Specialty s
JOIN Doctor d      ON d.specialty_id = s.specialty_id
JOIN Appointment a ON a.doctor_id = d.doctor_id
JOIN Visit v       ON v.appointment_id = a.appointment_id
JOIN Invoice i     ON i.visit_id = v.visit_id
GROUP BY s.specialty_id, s.specialty_name
ORDER BY billed_revenue DESC;

-- Q4: GROUP BY collections by payment method.
-- Purpose: Calculate transaction count and collected amount per method.
SELECT payment_method,
       COUNT(*) AS number_of_payments,
       SUM(amount) AS total_collected
FROM Payment
GROUP BY payment_method
ORDER BY total_collected DESC;

-- =============================================================
-- PART D: VIEW
-- =============================================================

CREATE OR REPLACE VIEW vw_patient_visit_summary AS
SELECT v.visit_id,
       p.medical_record_no,
       CONCAT(pp.first_name, ' ', pp.last_name) AS patient_name,
       a.appointment_datetime,
       CONCAT(dp.first_name, ' ', dp.last_name) AS doctor_name,
       s.specialty_name,
       v.diagnosis_summary,
       i.total_amount,
       COALESCE(SUM(pay.amount), 0) AS amount_paid,
       i.payment_status
FROM Visit v
JOIN Appointment a ON a.appointment_id = v.appointment_id
JOIN Patient p      ON p.patient_id = a.patient_id
JOIN Person pp      ON pp.person_id = p.patient_id
JOIN Doctor d       ON d.doctor_id = a.doctor_id
JOIN Person dp      ON dp.person_id = d.doctor_id
JOIN Specialty s    ON s.specialty_id = d.specialty_id
JOIN Invoice i      ON i.visit_id = v.visit_id
LEFT JOIN Payment pay ON pay.invoice_id = i.invoice_id
GROUP BY v.visit_id,
         p.medical_record_no,
         pp.first_name,
         pp.last_name,
         a.appointment_datetime,
         dp.first_name,
         dp.last_name,
         s.specialty_name,
         v.diagnosis_summary,
         i.total_amount,
         i.payment_status;

SELECT *
FROM vw_patient_visit_summary
ORDER BY visit_id;

-- =============================================================
-- PART E: PAYMENT STATUS TRIGGER
-- =============================================================

DELIMITER $$
CREATE TRIGGER trg_refresh_invoice_status_after_payment
AFTER INSERT ON Payment
FOR EACH ROW
BEGIN
    DECLARE paid_total DECIMAL(10,2);
    DECLARE invoice_total DECIMAL(10,2);

    SELECT COALESCE(SUM(amount), 0)
      INTO paid_total
      FROM Payment
     WHERE invoice_id = NEW.invoice_id;

    SELECT total_amount
      INTO invoice_total
      FROM Invoice
     WHERE invoice_id = NEW.invoice_id;

    UPDATE Invoice
       SET payment_status = CASE
           WHEN paid_total >= invoice_total THEN 'Paid'
           WHEN paid_total > 0 THEN 'Partially Paid'
           ELSE 'Unpaid'
       END
     WHERE invoice_id = NEW.invoice_id;
END$$
DELIMITER ;

-- Optional trigger test for invoice 4002.
-- Check status before payment:
-- SELECT invoice_id, total_amount, payment_status
-- FROM Invoice WHERE invoice_id = 4002;

-- Add a second payment to complete invoice 4002:
-- INSERT INTO Payment
-- (payment_id, invoice_id, received_by, payment_date,
--  amount, payment_method, reference_number)
-- VALUES
-- (5006, 4002, 12, NOW(), 158.75, 'Mada', 'MADA-TRIGGER-TEST-01');

-- Check status after payment; it should become Paid:
-- SELECT invoice_id, total_amount, payment_status
-- FROM Invoice WHERE invoice_id = 4002;

-- =============================================================
-- PART F: FINAL VERIFICATION
-- =============================================================

SHOW TABLES;
SHOW FULL TABLES WHERE Table_type = 'VIEW';
SHOW TRIGGERS;

SELECT COUNT(*) AS patient_count FROM Patient;
SELECT COUNT(*) AS doctor_count FROM Doctor;
SELECT COUNT(*) AS appointment_count FROM Appointment;
SELECT COUNT(*) AS visit_count FROM Visit;
SELECT COUNT(*) AS invoice_count FROM Invoice;
SELECT COUNT(*) AS payment_count FROM Payment;

SELECT * FROM Invoice ORDER BY invoice_id;
SELECT * FROM Payment ORDER BY payment_id;
