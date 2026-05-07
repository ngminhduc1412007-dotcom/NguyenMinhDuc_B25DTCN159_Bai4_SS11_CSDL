-- có 2 tham số in bao gồm id int và phone varchar
-- có 2 tham số out bao gồm total_due decimal và mess varchar

-- đề xuất 2 giải pháp 
-- giải pháp 1: dùng if/else
-- có id thì tìm theo id nếu không thì tìm theo phone nếu không có cả 2 thì báo lỗi 
-- giải pháp 2: dùng where để select bao gồm các điều kiện or 

-- so sánh giải pháp:
-- if/else dễ dùng, tối ưu hiệu năng và nhanh hơn so với where nhưng where dễ mở rộng hơn

-- thiết kế luuồng
-- nếu có id thì tìm theo id / không có thì tìm theo phone nếu có 
-- nếu có phone thì tìm theo phone / không có thì tìm theo id nếu có 
-- không có cả 2 thì hoặc không tồn tại trả về công nợ = 0 và báo lỗi 
-- nếu đủ điều kiện sẽ trả ra công nợ  và thông báp thành công

-- triển khai code 
DROP PROCEDURE IF EXISTS GetPatientDebt;

DELIMITER $$
CREATE PROCEDURE GetPatientDebt(
    IN p_patient_id INT,
    IN p_phone VARCHAR(15),
    OUT p_total_due DECIMAL(18,2),
    OUT p_message VARCHAR(255)
)
BEGIN
    IF p_patient_id IS NULL AND p_phone IS NULL THEN
        SET p_total_due = 0;
        SET p_message = 'Lỗi: Phải nhập ID hoặc Số điện thoại';
    ELSE
        IF p_patient_id IS NOT NULL THEN
            SELECT pi.total_due
            INTO p_total_due
            FROM Patient_Invoices pi
            JOIN Patients p
                ON pi.patient_id = p.patient_id
            WHERE p.patient_id = p_patient_id
            LIMIT 1;
        ELSE
            SELECT pi.total_due
            INTO p_total_due
            FROM Patient_Invoices pi
            JOIN Patients p
                ON pi.patient_id = p.patient_id
            WHERE p.phone = p_phone
            LIMIT 1;
        END IF;
        IF p_total_due IS NULL THEN
            SET p_total_due = 0;
            SET p_message = 'Không tìm thấy bệnh nhân';
        ELSE
            SET p_message = 'Tra cứu thành công';
        END IF;
    END IF;
END $$
DELIMITER $$

-- nghiệm thu 
-- chỉ có id
SET @due = 0;
SET @msg = '';
CALL GetPatientDebt(1, NULL, @due, @msg);
SELECT @due, @msg;
-- chỉ có phone
CALL GetPatientDebt(NULL, '0912222333', @due, @msg);
SELECT @due, @msg;
-- rỗng cả 2
CALL GetPatientDebt(NULL, NULL, @due, @msg);
SELECT @due, @msg;
-- không tồn tại
CALL GetPatientDebt(999, NULL, @due, @msg);
SELECT @due, @msg;