USE RikkeiClinicDB;

DELIMITER //

CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
	-- Lôi logic: Dùng NEW thay vì OLD khiến toàn bộ hệ thông bị "tê liệt"
	IF NEW.status = 'Completed' THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lỗi: Không được phép thao tác trên lịch khám này!';
	END IF;
END //

DELIMITER ;
-- Viết một câu lệnh UPDATE thử chuyển lịch khám có mã appointment_id = 104 từ trạng thái 'Pending' sang 'Completed' để quan sát lỗi do Trigger gây ra.
UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 104 ;
-- Trigger cũ vẫn chặn thao tác.
/*
GIẢI THÍCH: 
	Phải dùng OLD.status để kiểm tra vì OLD chứa trạng thái trước khi cập nhật
*/
-- Phần B: Sửa chữa mã nguồn
-- Viết lệnh DROP để xóa Trigger cũ.
DROP TRIGGER PreventStatusRevert;
-- Viết lệnh CREATE tạo lại Trigger PreventStatusRevert mới. Viết lại Trigger PreventStatusRevert để chặn UPDATE.
DELIMITER //

CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    -- Nếu trạng thái cũ đã là Completed thì cấm cập nhật
    IF OLD.status = 'Completed' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lỗi: Không được phép thay đổi lịch khám đã hoàn thành!';
    END IF;
END //

DELIMITER ;
-- CÂU LỆNH UPDATE KIỂM TRA
UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 104 ;
-- CẬP NHẬT LỖI
UPDATE Appointments
SET status = 'Pending'
WHERE appointment_id = 104 ;