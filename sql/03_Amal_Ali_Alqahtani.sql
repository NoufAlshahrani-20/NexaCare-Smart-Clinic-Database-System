-- =============================================================
-- NexaCare Smart Clinic Database System
-- Student: Amal Ali Alqahtani
-- Student ID: S240056068
-- Responsibility: Services, prescriptions, medicines, bridge tables,
--                 SELECT, JOIN, nested query, GROUP BY, and DELETE.
-- Execution order: Run this file THIRD, after Aishah's file.
-- =============================================================

USE nexacare_clinic_db;

-- =============================================================
-- PART A: SERVICE, PRESCRIPTION, AND MEDICINE TABLES
-- =============================================================

CREATE TABLE Service (
    service_id       INT PRIMARY KEY,
    service_name     VARCHAR(120) NOT NULL UNIQUE,
    service_category ENUM('Consultation','Laboratory','Procedure','Imaging','Preventive') NOT NULL,
    standard_fee     DECIMAL(8,2) NOT NULL CHECK (standard_fee >= 0),
    active_flag      BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

CREATE TABLE Visit_Service (
    visit_id    INT NOT NULL,
    service_id  INT NOT NULL,
    quantity    SMALLINT UNSIGNED NOT NULL DEFAULT 1,
    charged_fee DECIMAL(8,2) NOT NULL CHECK (charged_fee >= 0),
    PRIMARY KEY (visit_id, service_id),
    CONSTRAINT fk_visit_service_visit
        FOREIGN KEY (visit_id) REFERENCES Visit(visit_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_visit_service_service
        FOREIGN KEY (service_id) REFERENCES Service(service_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Prescription (
    prescription_id      INT PRIMARY KEY,
    visit_id             INT NOT NULL UNIQUE,
    issued_at            DATETIME NOT NULL,
    general_instructions VARCHAR(300),
    CONSTRAINT fk_prescription_visit
        FOREIGN KEY (visit_id) REFERENCES Visit(visit_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Medicine (
    medicine_id    INT PRIMARY KEY,
    generic_name   VARCHAR(100) NOT NULL,
    brand_name     VARCHAR(100),
    dosage_form    ENUM('Tablet','Capsule','Syrup','Cream','Injection','Drops') NOT NULL,
    strength       VARCHAR(40) NOT NULL,
    unit_price     DECIMAL(8,2) NOT NULL CHECK (unit_price >= 0),
    stock_quantity INT UNSIGNED NOT NULL,
    reorder_level  INT UNSIGNED NOT NULL,
    CONSTRAINT uq_medicine
        UNIQUE (generic_name, strength, dosage_form)
) ENGINE=InnoDB;

CREATE TABLE Prescription_Item (
    prescription_id INT NOT NULL,
    medicine_id     INT NOT NULL,
    dosage          VARCHAR(80) NOT NULL,
    frequency       VARCHAR(80) NOT NULL,
    duration_days   SMALLINT UNSIGNED NOT NULL,
    quantity        SMALLINT UNSIGNED NOT NULL,
    PRIMARY KEY (prescription_id, medicine_id),
    CONSTRAINT fk_rx_item_prescription
        FOREIGN KEY (prescription_id) REFERENCES Prescription(prescription_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_rx_item_medicine
        FOREIGN KEY (medicine_id) REFERENCES Medicine(medicine_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE INDEX idx_medicine_stock
    ON Medicine(stock_quantity, reorder_level);

-- =============================================================
-- PART B: DATA POPULATION
-- =============================================================

INSERT INTO Service
(service_id, service_name, service_category, standard_fee, active_flag)
VALUES
(1, 'Clinical Consultation',  'Consultation', 150.00, TRUE),
(2, 'Complete Blood Count',   'Laboratory',    80.00, TRUE),
(3, 'Skin Allergy Test',      'Procedure',    120.00, TRUE),
(4, 'Abdominal Ultrasound',   'Imaging',      250.00, TRUE),
(5, 'Seasonal Vaccination',   'Preventive',   100.00, TRUE),
(6, 'Temporary Test Service', 'Procedure',     10.00, FALSE);

INSERT INTO Visit_Service
(visit_id, service_id, quantity, charged_fee)
VALUES
(2001, 1, 1, 150.00),
(2001, 2, 1,  80.00),
(2002, 1, 1, 180.00),
(2003, 1, 1, 200.00),
(2003, 3, 1, 120.00),
(2004, 1, 1, 190.00),
(2004, 4, 1, 250.00),
(2005, 1, 1, 220.00);

INSERT INTO Prescription
(prescription_id, visit_id, issued_at, general_instructions)
VALUES
(3001, 2001, '2026-06-15 09:35:00', 'Take medication after food when needed.'),
(3002, 2002, '2026-06-16 11:05:00', 'Complete the full antibiotic course.'),
(3003, 2003, '2026-06-17 11:45:00', 'Avoid known allergens and fragranced products.'),
(3004, 2004, '2026-06-18 13:40:00', 'Avoid late meals, caffeine, and spicy food.'),
(3005, 2005, '2026-06-19 16:05:00', 'Use only as instructed and return for annual review.');

INSERT INTO Medicine
(medicine_id, generic_name, brand_name, dosage_form, strength,
 unit_price, stock_quantity, reorder_level)
VALUES
(1, 'Paracetamol',    'Panadol',   'Tablet',  '500 mg', 0.50, 250, 50),
(2, 'Amoxicillin',    'Amoxil',    'Capsule', '500 mg', 1.20, 120, 30),
(3, 'Cetirizine',     'Zyrtec',    'Tablet',  '10 mg',  0.90,  80, 20),
(4, 'Hydrocortisone', 'Cortiderm', 'Cream',   '1%',     9.50,  15, 20),
(5, 'Omeprazole',     'Losec',     'Capsule', '20 mg',  1.50,  30, 35);

INSERT INTO Prescription_Item
(prescription_id, medicine_id, dosage, frequency,
 duration_days, quantity)
VALUES
(3001, 1, '1 tablet',   'Every 8 hours when needed', 5,  15),
(3002, 2, '1 capsule',  'Three times daily',         7,  21),
(3002, 1, '1 tablet',   'Every 8 hours when needed', 3,   9),
(3003, 3, '1 tablet',   'Once daily',               10,  10),
(3003, 4, 'Thin layer', 'Twice daily',               7,   1),
(3004, 5, '1 capsule',  'Once daily before food',   30,  30),
(3005, 1, '1 tablet',   'When needed',               3,   6),
(3005, 3, '1 tablet',   'Once daily when needed',    5,   5);

-- =============================================================
-- PART C: AMAL SQL OPERATIONS
-- =============================================================

-- Q1: SELECT medicines at or below their reorder level.
-- Purpose: Identify medicines that need restocking.
SELECT medicine_id,
       generic_name,
       brand_name,
       stock_quantity,
       reorder_level
FROM Medicine
WHERE stock_quantity <= reorder_level
ORDER BY stock_quantity;

-- Q2: JOIN prescriptions with their medicines.
-- Purpose: Display medicine instructions for each prescription.
SELECT p.prescription_id,
       m.generic_name,
       m.brand_name,
       pi.dosage,
       pi.frequency,
       pi.duration_days,
       pi.quantity
FROM Prescription p
JOIN Prescription_Item pi
  ON pi.prescription_id = p.prescription_id
JOIN Medicine m
  ON m.medicine_id = pi.medicine_id
ORDER BY p.prescription_id, m.generic_name;

-- Q3: Nested query for medicines below average stock quantity.
-- Purpose: Compare each medicine stock with the database average.
SELECT medicine_id,
       generic_name,
       stock_quantity
FROM Medicine
WHERE stock_quantity <
      (SELECT AVG(stock_quantity) FROM Medicine)
ORDER BY stock_quantity;

-- Q4: Aggregate services by category.
-- Purpose: Count services and calculate average standard fee by category.
SELECT service_category,
       COUNT(*) AS number_of_services,
       AVG(standard_fee) AS average_fee
FROM Service
GROUP BY service_category
ORDER BY service_category;

-- Q5: DELETE a temporary inactive test service.
-- Purpose: Demonstrate safe deletion using an ID and status condition.
SELECT * FROM Service WHERE service_id = 6;

DELETE FROM Service
WHERE service_id = 6
  AND active_flag = FALSE;

SELECT service_id, service_name, active_flag
FROM Service
ORDER BY service_id;

-- Verification statements for screenshots.
SELECT * FROM Visit_Service ORDER BY visit_id, service_id;
SELECT * FROM Prescription ORDER BY prescription_id;
SELECT * FROM Medicine ORDER BY medicine_id;
SELECT * FROM Prescription_Item
ORDER BY prescription_id, medicine_id;
