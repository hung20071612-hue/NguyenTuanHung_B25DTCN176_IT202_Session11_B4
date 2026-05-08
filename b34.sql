CREATE DATABASE ClinicDB;
USE ClinicDB;


CREATE TABLE Patients (
    PatientID INT PRIMARY KEY,
    FullName VARCHAR(100),
    Phone VARCHAR(15) UNIQUE
);


CREATE TABLE PatientDebts (
    DebtID INT PRIMARY KEY AUTO_INCREMENT,
    PatientID INT,
    DebtAmount DECIMAL(12,2),
    FOREIGN KEY (PatientID) REFERENCES Patients(PatientID)
);



INSERT INTO Patients (PatientID, FullName, Phone)
VALUES
(1, 'Nguyen Van A', '0901111111'),
(2, 'Tran Thi B', '0902222222'),
(3, 'Le Van C', '0903333333'),
(4, 'Pham Thi D', '0904444444'),
(5, 'Hoang Van E', '0905555555');



INSERT INTO PatientDebts (PatientID, DebtAmount)
VALUES
(1, 500000),
(1, 200000),
(2, 150000),
(3, 1000000),
(5, 300000);


DELIMITER //
CREATE PROCEDURE GetPatientDebt(IN p_id INT, IN p_phone VARCHAR(15), OUT total_due DEC(18,2), OUT messages VARCHAR(100))
BEGIN
	DECLARE v_count INT;
	-- BOTH NULL
    IF p_id IS NULL AND p_phone IS NULL THEN
		SET total_due = 0;
		SET messages = 'Vui lòng nhập mã bệnh nhân và số điện thoại';
        
    -- SEARCH BY BOTH    
	ELSEIF p_id IS NOT NULL AND p_phone IS NOT NULL THEN
		SELECT COUNT(*)
        INTO v_count
        FROM Patients
        WHERE p_phone = Phone AND  p_id = PatientID;
        
        IF v_count = 0 THEN
			SET total_due = 0;
            SET messages = 'Không tìm thấy bệnh nhân';
        ELSE
			SELECT COALESCE(SUM(pb.DebtAmount),0)
            INTO total_due
            FROM PatientDebts pb
            JOIN Patients p ON pb.PatientID = p.PatientID
            WHERE p_id = p.PatientID AND p_phone = p.Phone;
            
            
            SET messages = 'Đã tìm thấy bệnh nhân theo cả mã và số điện thoại!';
		END IF;
            
            
	-- SEARCH BY ID
	ELSEIF p_id IS NOT NULL THEN
       SELECT COUNT(*)
        INTO v_count
        FROM Patients
        WHERE p_id = PatientID;
        
        IF v_count = 0 THEN
			SET total_due = 0;
            SET messages = 'Không tìm thấy bệnh nhân';
		ELSE 
			SELECT COALESCE(SUM(pb.DebtAmount),0)
            INTO total_due
            FROM PatientDebts
            WHERE p_id = PatientID ;
            
            SET messages = 'Đã tìm thấy bệnh nhân theo mã!';
		END IF;
        
	-- SEARCH BY PHONE
	ELSEIF p_phone IS NOT NULL THEN
		SELECT COUNT(*)
        INTO v_count
        FROM Patients
        WHERE p_phone = Phone;
        
        IF v_count = 0 THEN
			SET total_due = 0;
            SET messages = 'Không tìm thấy bệnh nhân';
        ELSE
			SELECT COALESCE(SUM(pb.DebtAmount),0)
            INTO total_due
            FROM PatientDebts pb
            JOIN Patients p ON pb.PatientID = p.PatientID
            WHERE p_phone = p.Phone;
            
            SET messages = 'Đã tìm thấy bệnh nhân theo số điện thoại!';
		END IF;
       
    END IF;

END //
DELIMITER ;

-- Chỉ truyền ID
CALL GetPatientDebt(1, NULL, @total_due, @messages);
SELECT @total_due, @messages;


-- Chỉ truyền Phone
CALL GetPatientDebt(NULL, '0903333333', @total_due, @messages);
SELECT @total_due, @messages;


-- Truyền NULL cả 2
CALL GetPatientDebt(NULL, NULL, @total_due, @messages);
SELECT @total_due, @messages;


-- Truyền dữ liệu không tồn tại
CALL GetPatientDebt(999, '0999999999', @total_due, @messages);
SELECT @total_due, @messages;