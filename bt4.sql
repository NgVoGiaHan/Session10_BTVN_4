-- 1. THIẾT KẾ BẢNG VÀ CẤU TRÚC (DDL)
CREATE DATABASE IF NOT EXISTS PharmacyDB;
USE PharmacyDB;

CREATE TABLE Pharmacy_Inventory (
    Inventory_ID INT AUTO_INCREMENT PRIMARY KEY,
    Drug_Name VARCHAR(255),
    Batch_Number VARCHAR(50),
    Expiry_Date DATE,
    Quantity INT
);

-- 2. TRIỂN KHAI INDEX

-- Cách 1: Đánh 2 Index đơn (Single Index) - Kém hiệu quả hơn cho tìm kiếm đồng thời
CREATE INDEX idx_drug_name ON Pharmacy_Inventory(Drug_Name);
CREATE INDEX idx_expiry_date ON Pharmacy_Inventory(Expiry_Date);

-- Xóa index đơn để thử nghiệm cách 2
DROP INDEX idx_drug_name ON Pharmacy_Inventory;
DROP INDEX idx_expiry_date ON Pharmacy_Inventory;

-- Cách 2: Đánh Composite Index (Index hỗn hợp) - Tối ưu nhất cho yêu cầu đề bài
CREATE INDEX idx_drug_expiry ON Pharmacy_Inventory(Drug_Name, Expiry_Date);

-- 3. PHÂN TÍCH KỸ THUẬT VỚI EXPLAIN
-- Khi chạy câu lệnh này, MySQL sẽ dùng idx_drug_expiry để lọc cả 2 điều kiện cùng lúc
EXPLAIN SELECT * FROM Pharmacy_Inventory 
WHERE Drug_Name = 'Paracetamol' 
  AND Expiry_Date < '2026-01-01';

-- 4. GIẢI THÍCH HIỆN TƯỢNG VÔ HIỆU HÓA INDEX VÀ GIẢI PHÁP

-- Hiện tượng:
-- Câu lệnh tìm kiếm sau sẽ làm Index bị "vô hiệu hóa" (Full Table Scan):
-- SELECT * FROM Pharmacy_Inventory WHERE Drug_Name LIKE '%Para%';

-- Giải thích: 
-- Index trong MySQL (B-Tree) được sắp xếp từ trái sang phải. 
-- Việc đặt dấu '%' ở đầu khiến Database không biết bắt đầu tìm từ đâu trong danh sách đã sắp xếp, 
-- buộc nó phải đọc từng dòng một (giống như tìm từ trong từ điển mà không biết chữ cái đầu).

-- Giải pháp khắc phục:
-- 1. Sử dụng Full-text Search (Nếu muốn tìm kiếm nhanh giữa chuỗi):
-- ALTER TABLE Pharmacy_Inventory ADD FULLTEXT(Drug_Name);
-- SELECT * FROM Pharmacy_Inventory WHERE MATCH(Drug_Name) AGAINST('Para');

-- 2. Thay đổi quy tắc nhập liệu: Chỉ sử dụng LIKE 'Para%' (Tìm kiếm tiền tố). 
-- Cách này giữ được hiệu năng của B-Tree Index.