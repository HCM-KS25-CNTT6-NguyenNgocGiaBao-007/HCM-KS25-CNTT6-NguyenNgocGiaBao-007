CREATE DATABASE hospital_manage_db;
USE hospital_manage_db;

-- Phần 1: DDL - Thiết kế CSDL

CREATE TABLE patients (
	patient_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(50) NOT NULL,
    phone_number VARCHAR(11) UNIQUE,
    gender ENUM('Male','Female'),
    date_of_birth DATETIME DEFAULT(CURRENT_TIMESTAMP)
);

CREATE TABLE doctors (
	doctor_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(50) NOT NULL,
    specialty VARCHAR(50) NOT NULL,
    phone_number VARCHAR(11) UNIQUE,
    rating DECIMAL(2,1) DEFAULT 5.0
);

CREATE TABLE appointments (
	appointment_id VARCHAR(50) PRIMARY KEY,
    patient_id INT,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    doctor_id INT,
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id),
    appointment_time DATETIME NOT NULL,
    fee INT CHECK(fee > 0),
    status ENUM('Booked','Completed','Cancelled')
);

CREATE TABLE medical_records (
	record_id VARCHAR(50) PRIMARY KEY,
    appointment_id VARCHAR(50),
    FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id),
    symptoms TEXT NOT NULL,
    diagnosis VARCHAR(100) NOT NULL,
    prescription TEXT NOT NULL,
    record_date DATETIME DEFAULT(CURRENT_TIMESTAMP)
);

CREATE TABLE visit_log (
	log_id INT PRIMARY KEY AUTO_INCREMENT,
    record_id VARCHAR(50),
    FOREIGN KEY (record_id) REFERENCES medical_records(record_id),
	doctor_id INT,
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id),
    log_time DATETIME NOT NULL,
    note TEXT 
);

-- Phần 2: DML - INSERT, UPDATE, DELETE

-- Câu 1:
INSERT INTO patients ()
VALUES
(1,'Nguyen Thi Lan','0901234567','Female','1999-12-03'),
(2,'Tran Van Minh','0902345678','Male','1996-11-25'),
(3,'Le Hoai Phuong','0913456789','Female','2001-08-07'),
(4,'Pham Duc Anh','0984567890','Male','1998-01-19'),
(5,'Hoang Ngoc Mai','0975678901','Female','2000-09-30');

INSERT INTO doctors ()
VALUES
(1,'BS. Nguyen Van Hai','Noi','0931112223', 4.8),
(2,'BS. Tran Thu Ha','Nhi','0932223334', 5),
(3,'BS. Le Quoc Tuan','Ngoai','0933334445', 4.6),
(4,'BS. Pham Minh Chau','Da lieu','0934445556', 4.9),
(5,'BS. Hoang Gia Bao','Tim mach','0935556667', 4.7);

INSERT INTO appointments ()
VALUES 
('7001', 1, 1, '2024-05-20 08:00:00', '200000', 'Booked'),
('7002', 2, 2, '2024-05-20 09:30:00', '250000', 'Completed'),
('7003', 3, 3, '2024-05-20 10:15:00', '300000', 'Booked'),
('7004', 4, 5, '2024-05-21 07:00:00', '350000', 'Completed'),
('7005', 5, 4, '2024-05-21 08:45:00', '220000', 'Cancelled');

INSERT INTO medical_records ()
VALUES 
('8001', '7002', 'Sốt cao, ho', 'Viêm họng', 'Paracetamol + siro ho', '2024-05-20 10:00:00'),
('8002', '7004', 'Đau ngực nhẹ', 'Theo dõi tim mạch', 'Vitamin + tái khám', '2024-05-21 08:00:00'),
('8003', '7001', 'Đau bụng', 'Rối loạn tiêu hóa', 'Men tiêu hóa', '2024-05-20 09:00:00'),
('8004', '7003', 'Đau vai gáy', 'Căng cơ', 'Giảm đau + nghỉ ngơi', '2024-05-20 11:00:00'),
('8005', '7005', 'Ngứa da', 'Dị ứng', 'Thuốc bôi ngoài da', '2024-05-21 09:00:00');

INSERT INTO visit_log ()
VALUES 
(1, '8003', 1, '2024-05-20 09:05:00', 'Đã khám lần đầu'),
(2, '8001', 2, '2024-05-20 10:05:00', 'Hoàn tất khám'),
(3, '8004', 3, '2024-05-20 11:10:00', 'Tư vấn vật lý trị liệu'),
(4, '8002', 4, '2024-05-21 08:10:00', 'Hướng dẫn tái khám'),
(5, '8004', 5, '2024-05-21 09:05:00', 'Bệnh nhân hủy hẹn');

-- Câu 2:
SET SQL_SAFE_UPDATES = 0;
UPDATE appointments AS a
JOIN patients AS p ON a.patient_id = p.patient_id
SET fee = fee * 1.1
WHERE status = 'Completed'
  AND YEAR(date_of_birth) > 2000;

DELETE FROM visit_log
WHERE log_time < '2024-05-20';

-- Phần 3: TRUY VẤN CƠ BẢN

-- Câu 1:
SELECT full_name, specialty, rating FROM doctors
WHERE rating > 4.7 AND specialty = 'Nhi';

-- Câu 2:
SELECT full_name, phone_number FROM patients
WHERE date_of_birth BETWEEN '1998-01-01'AND'2001-12-31' AND  phone_number LIKE '090%';

-- Câu 3:
SELECT appointment_id, appointment_time, fee
FROM appointments
ORDER BY fee DESC
LIMIT 2 OFFSET 2;

-- Phần 4: TRUY VẤN NÂNG CAO

-- Câu 1:
SELECT p.full_name, d.full_name, d.specialty, a.fee, a.appointment_time
FROM appointments AS a
JOIN doctors AS d ON a.doctor_id = d.doctor_id
JOIN patients AS p ON a.patient_id = p.patient_id;

-- Câu 2:
SELECT d.full_name, SUM(a.fee) AS tong_phi_kham
FROM appointments AS a
JOIN doctors AS d ON a.doctor_id = d.doctor_id
WHERE status = 'Completed'
GROUP BY d.full_name;

-- Câu 3:
SELECT doctor_id, full_name, rating 
FROM doctors
WHERE rating = (SELECT MAX(rating) FROM doctors);

-- Phần 5: INDEX & VIEW

-- Câu 1: 
CREATE INDEX idx_status_appointments
ON appointments(status,fee);

-- Câu 2:
CREATE VIEW v_show_doctors AS 
SELECT d.full_name, COUNT(status), SUM(a.fee)
FROM appointments AS a
JOIN doctors AS d ON a.doctor_id = d.doctor_id
WHERE status <> 'Cancelled'
GROUP BY d.full_name;

-- Phần 6: TRIGGER

-- Câu 1:
DELIMITER //

CREATE TRIGGER trg_after_update_appointments
AFTER UPDATE appointments FOR EACH ROW
BEGIN

END //
DELIMITER ;

-- Câu 2:
DELIMITER //

CREATE TRIGGER trg_after_update_appointments
AFTER UPDATE appointments FOR EACH ROW
BEGIN

END //
DELIMITER ;



















