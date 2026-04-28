CREATE DATABASE system_garden_technology;
USE system_garden_technology;

-- Tạo bảng
CREATE TABLE Zones (
    zone_id VARCHAR(5) PRIMARY KEY,
    zone_name VARCHAR(100) NOT NULL,
    area_square_meters DECIMAL(10,2) NOT NULL CHECK (area_square_meters > 0),
    light_condition VARCHAR(50) NOT NULL,
    status VARCHAR(20) NOT NULL
);

CREATE TABLE Crops (
    crop_id VARCHAR(5) PRIMARY KEY,
    crop_name VARCHAR(100) UNIQUE NOT NULL,
    growth_time_days INT NOT NULL,
    water_requirement VARCHAR(50) NOT NULL,
    expected_yield DECIMAL(10,2) NOT NULL,
    fertilizer_type VARCHAR(50) 
);

CREATE TABLE Planting_Logs (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    zone_id VARCHAR(5) NOT NULL,
    crop_id VARCHAR(5) NOT NULL,
    planting_date DATE NOT NULL,
    last_watered DATETIME,
    is_automated BOOLEAN DEFAULT 1, -- mặc định tự động
    FOREIGN KEY (zone_id) REFERENCES Zones(zone_id),
    FOREIGN KEY (crop_id) REFERENCES Crops(crop_id),UNIQUE (zone_id, crop_id)
);

CREATE TABLE Harvests (
    harvest_id INT AUTO_INCREMENT PRIMARY KEY,
    log_id INT NOT NULL,
    harvest_date DATE NOT NULL,
    actual_yield DECIMAL(10,2) NOT NULL,
    quality_grade VARCHAR(10) NOT NULL,
    FOREIGN KEY (log_id) REFERENCES Planting_Logs(log_id)
);
-- Chèn dữ liệu
INSERT INTO Zones VALUES
('Z01','Khu nhà màng 01',50.5,'Full Sun','Occupied'),
('Z02','Khu thủy canh 02',30.0,'Partial Shade','Occupied'),
('Z03','Vườn rau gia vị',15.0,'Full Sun','Available'),
('Z04','Nhà kính trung tâm',100.0,'Full Sun','Occupied'),
('Z05','Khu thực nghiệm',25.0,'Shade','Maintenance');

INSERT INTO Crops (crop_id,crop_name,growth_time_days,water_requirement,expected_yield)
VALUES
('C01','Xà lách thủy tinh',45,'High',2.5),
('C02','Cà chua Cherry',90,'Medium',5.0),
('C03','Cải bó xôi',35,'High',1.8),
('C04','Dưa lưới Nhật',85,'Medium',4.0),
('C05','Ớt chuông',110,'Medium',3.5);

INSERT INTO Planting_Logs (log_id,zone_id,crop_id,planting_date,last_watered,is_automated)
VALUES
(1,'Z01','C02','2025-10-01','2025-11-10 08:00:00',1),
(2,'Z02','C01','2025-11-05','2025-11-10 17:30:00',1),
(3,'Z01','C03','2025-11-08',NULL,0),
(4,'Z04','C04','2025-09-15','2025-11-11 09:00:00',1),
(5,'Z04','C05','2025-11-01','2025-11-11 10:00:00',1);

INSERT INTO Harvests (harvest_id,log_id,harvest_date,actual_yield,quality_grade)
VALUES
(1,1,'2025-12-30',250.0,'A'),
(2,4,'2025-12-10',380.5,'A'),
(3,6,'2025-11-25',65.0,'B'),
(4,2,'2025-12-20',0.0,'C');

-- Tăng thêm 10%
UPDATE Crops 
SET expected_yield = expected_yield * 1.1 
WHERE crop_id='C01';

-- cập nhật status
UPDATE Zones 
SET status='Maintenance' 
WHERE zone_id='Z03';

-- xoá các bản ghi
DELETE FROM Harvests 
WHERE actual_yield=0 OR quality_grade='C';

-- liệt các loại cây
SELECT * FROM Crops WHERE growth_time_days < 50;

-- 11 lấy thông tin các khu vực có điều kiện 'Full Sun'
SELECT zone_name, area_square_meters 
FROM Zones 
WHERE light_condition='Full Sun';

-- 12 hiển thị danh sách theo sản lượng giảm dần
SELECT crop_name, expected_yield 
FROM Crops ORDER BY expected_yield DESC;

-- 13 lấy 3 nhật ký mới nhất
SELECT * FROM Planting_Logs ORDER BY planting_date DESC LIMIT 3;

-- 14 hiển thi bỏ qua khu vực đầu lấy 2 khu vực tiêp theo
SELECT zone_name, status FROM Zones LIMIT 1,2;

-- 15 cập nhật 
UPDATE Planting_Logs 
SET last_watered = NOW() 
WHERE is_automated = 1;

-- 16 chuyển toàn bộ thành in hoa
UPDATE Crops SET crop_name = UPPER(crop_name);

-- 17 xoá các khu vực có trạng thái  'Maintenance' 
DELETE FROM Planting_Logs 
WHERE zone_id IN (SELECT zone_id 
FROM Zones 
WHERE status='Maintenance');
DELETE FROM Zones WHERE status='Maintenance';


-- 18 hiển thị các khu vực có cây trông có trạng thái  'Occupied'
SELECT l.log_id, z.zone_name, c.crop_name, l.planting_date
FROM Planting_Logs l
JOIN Zones z ON l.zone_id=z.zone_id
JOIN Crops c ON l.crop_id=c.crop_id
WHERE z.status='Occupied';

-- liệt kê tất cả các khu vực 
SELECT z.zone_name, COUNT(l.log_id) AS so_lan_trong
FROM Zones z LEFT JOIN Planting_Logs l ON z.zone_id=l.zone_id
GROUP BY z.zone_name;

-- 20 tính tổng sản lượng thực tế
SELECT c.crop_name, SUM(h.actual_yield) AS tong_san_luong
FROM Harvests h
JOIN Planting_Logs l ON h.log_id=l.log_id
JOIN Crops c ON l.crop_id=c.crop_id
GROUP BY c.crop_name;

SELECT crop_name, expected_yield
FROM Crops
WHERE expected_yield > (SELECT AVG(expected_yield) FROM Crops);
-- 23 hiển thị các tên khu vực
SELECT z.zone_name
FROM Zones z
JOIN Planting_Logs l ON z.zone_id=l.zone_id
JOIN Crops c ON l.crop_id=c.crop_id
WHERE c.crop_name='CÀ CHUA CHERRY';

