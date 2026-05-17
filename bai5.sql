/*
	Để đảm bảo nguyên tắc Zero-Duplication (Không nhân bản bảng vật lý gây lãng phí bộ nhớ và sai lệch dữ liệu), hệ thống sẽ cấu hình 2 View độc lập đóng vai trò là các lớp bảo mật bề mặt:doctor_medical_records_view (Phân quyền cho Bác sĩ): Chỉ hiển thị các thông tin phục vụ chuyên môn khám chữa bệnh.Danh sách cột: record_id, patient_name, diagnosis. (Ẩn hoàn toàn các cột chi phí).cashier_medical_records_view (Phân quyền cho Thu ngân): Chỉ hiển thị thông tin định danh và dữ liệu liên quan đến hóa đơn, viện phí.Danh sách cột: record_id, patient_name, total_cost, paid_amount, payment_status (Cột ảo). (Ẩn hoàn toàn cột chẩn đoán bệnh lý diagnosis).2. Giải pháp kỹ thuậtXử lý cột ảo (payment_status): Sử dụng cấu trúc rẽ nhánh CASE WHEN ... THEN ... ELSE ... END trực tiếp trong câu lệnh SELECT của View để tính toán động trạng thái dựa trên việc so sánh giữa paid_amount (Số tiền đã trả) và total_cost (Tổng chi phí).Chặn cập nhật số âm: Để cho phép Thu ngân cập nhật được trường paid_amount nhưng phải chặn được giá trị âm ($< 0$), chúng ta sẽ tích hợp mệnh đề lọc WHERE paid_amount >= 0 kết hợp với ràng buộc WITH CHECK OPTION ở cuối định nghĩa View.
*/
USE rikkei_clinic_db;
CREATE VIEW doctor_medical_records_view AS
SELECT 
    record_id,
    patient_name,
    diagnosis
FROM medical_records;
CREATE VIEW cashier_medical_records_view AS
SELECT 
    record_id,
    patient_name,
    total_cost,
    paid_amount,
    CASE 
        WHEN paid_amount < total_cost THEN N'Còn nợ'
        ELSE N'Hoàn tất'
    END AS payment_status
FROM medical_records
WHERE paid_amount >= 0
WITH CHECK OPTION;
SELECT * FROM doctor_medical_records_view;
SELECT * FROM cashier_medical_records_view;
UPDATE cashier_medical_records_view 
SET paid_amount = -500000 
WHERE record_id = 1;