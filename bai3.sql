CREATE DATABASE ClinicDB;
USE ClinicDB;

CREATE TABLE Medicines (
    medicine_id INT PRIMARY KEY,
    medicine_name VARCHAR(100),
    stock_quantity INT,
    price DECIMAL(18,2)
);

CREATE TABLE Patient_Debts (
    patient_id INT PRIMARY KEY,
    total_debt DECIMAL(18,2)
);

INSERT INTO Medicines
VALUES
(1, 'Paracetamol', 50, 10000),
(2, 'Amoxicillin', 5, 20000);

INSERT INTO Patient_Debts
VALUES
(1, 0),
(2, 0);
DROP PROCEDURE IF EXISTS IssueMedicine;
DELIMITER //
CREATE PROCEDURE IssueMedicine(
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(18,2);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Loi he thong';
    END;

    START TRANSACTION;

    SELECT stock_quantity, price
    INTO v_stock, v_price
    FROM Medicines
    WHERE medicine_id = p_medicine_id;
    IF p_quantity > v_stock THEN

        ROLLBACK;

        SET p_message = 'Loi: So luong ton kho khong du';

    ELSE

        UPDATE Medicines
        SET stock_quantity = stock_quantity - p_quantity
        WHERE medicine_id = p_medicine_id;

        UPDATE Patient_Debts
        SET total_debt = total_debt + (p_quantity * v_price)
        WHERE patient_id = p_patient_id;

        COMMIT;

        SET p_message = 'Da cap phat thanh cong';

    END IF;

END //

DELIMITER ;
CALL IssueMedicine(1, 1, 10, @msg);
SELECT @msg;
CALL IssueMedicine(1, 2, 10, @msg);
SELECT @msg;
SELECT * FROM Medicines;
SELECT * FROM Patient_Debts;