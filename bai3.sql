/*
Vì sao NOT EXISTS thắng NOT IN?
==> cách database “duyệt dữ liệu”

1.NOT IN (cách của bạn A)
	WHERE student_id NOT IN (SELECT student_id FROM Payments ...)
    Cách hoạt động:
			Chạy subquery trước → lấy toàn bộ danh sách student_id
			Lưu thành 1 tập (có thể rất lớn)
			So sánh từng dòng bên ngoài với tập đó
2.NOT EXISTS (cách của bạn B)
	Với mỗi dòng Students, database làm:
    for mỗi student:
    tìm trong Payments xem có bản ghi không
    nếu thấy 1 dòng → STOP ngay (không cần tìm tiếp)

*/
-- Bảng học viên
CREATE TABLE Students (
    id INT PRIMARY KEY,
    email VARCHAR(255) NOT NULL
);

-- Bảng thanh toán
CREATE TABLE Payments (
    id INT PRIMARY KEY,
    student_id INT,
    amount DECIMAL(12,2),
    payment_date DATE,
    FOREIGN KEY (student_id) REFERENCES Students(id)
);
-- lấy dữ liệu tham khảo 
INSERT INTO Students (id, email) VALUES
(1, 'a@gmail.com'),
(2, 'b@gmail.com'),
(3, 'c@gmail.com'),
(4, 'd@gmail.com'),
(5, 'e@gmail.com'),
(6, 'f@gmail.com'),
(7, 'g@gmail.com'),
(8, 'h@gmail.com'),
(9, 'i@gmail.com'),
(10,'j@gmail.com');

INSERT INTO Payments (id, student_id, amount, payment_date) VALUES
-- Có mua trong 2024 (sẽ bị loại)
(1, 1, 500000, '2024-01-10'),
(2, 2, 300000, '2024-03-15'),
(3, 6, 800000, '2024-07-20'),

-- Có mua nhưng KHÔNG phải 2024 (vẫn được tính là "ngủ đông")
(4, 3, 400000, '2023-05-01'),
(5, 7, 600000, '2022-09-09'),

-- Mua nhiều lần (có cả 2024 → vẫn bị loại)
(6, 4, 200000, '2023-02-02'),
(7, 4, 900000, '2024-08-08'),

-- NULL test (trường hợp nguy hiểm với NOT IN)
(8, NULL, 100000, '2024-06-01');


SELECT s.email
FROM Students s
WHERE NOT EXISTS (
    SELECT 1
    FROM Payments p
    WHERE p.student_id = s.id
      AND YEAR(p.payment_date) = 2024
);