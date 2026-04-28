CREATE DATABASE test;
USE test;

CREATE TABLE Games (
	game_id VARCHAR(5) NOT NULL PRIMARY KEY,
    game_name VARCHAR(100) NOT NULL UNIQUE,
    genre VARCHAR(50) NOT NULL,
    developer VARCHAR(100) NOT NULL
);

CREATE TABLE Matches (
	match_id VARCHAR(5) NOT NULL PRIMARY KEY,
    game_id VARCHAR(5) NOT NULL,
    arena_name VARCHAR(50) NOT NULL,
    start_time DATETIME NOT NULL,
    entry_fee DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY(game_id) REFERENCES Games(game_id)
);

CREATE TABLE Players (
	player_id VARCHAR(5) NOT NULL PRIMARY KEY,
    nickname VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    rank_level VARCHAR(50) NOT NULL
);

CREATE TABLE Registrations (
	reg_id INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
    match_id VARCHAR(5) NOT NULL,
    player_id VARCHAR(5) NOT NULL,
    team_name VARCHAR(50) NOT NULL,
    status ENUM('Confirmed', 'Pending', 'Canceled') NOT NULL,
    FOREIGN KEY(match_id) REFERENCES Matches(match_id),
    FOREIGN KEY(player_id) REFERENCES Players(player_id)
);

INSERT INTO Games(game_id,game_name,genre,developer)
VALUES
('G01','League of Legends','MOBA','Riot'),
('G02','Valorant','FPS','Riot'),
('G03','DOTA 2','MOBA','Valve'),
('G04','CS2','FPS','Valve');

INSERT INTO Matches(match_id,game_id,arena_name,start_time,entry_fee)
VALUES
('S01','G01','Stadium A','2025-11-10 18:00:00',500000.00),
('S02','G02','Stadium B','2025-11-10 20:00:00',300000.00),
('S03','G01','Stadium A','2025-11-11 09:00:00',200000.00),
('S04','G04','Online Server','2025-11-12 14:00:00',150000.00);

INSERT INTO Players(player_id,nickname,email,rank_level)
VALUES
('P01','Faker','faker@t1.com','Challenger'),
('P02','TenZ','tenz@sentinels.com','Radiant'),
('P03','S1mple','simple@navi.com','Global Elite');

INSERT INTO  (match_id,player_id,team_name,status)
VALUES 
('S01','P01','T1','Confirmed'),
('S02','P02','Sentinels','Confirmed'),
('S01','P03','NAVI','Canceled'),
('S04','P01','T1','Confirmed'),
('S03','P02','MixTeam','Pending');

-- Trận đấu 'S01' có quy mô lớn, tăng lệ phí (entry_fee) thêm 15%.
UPDATE Matches
SET entry_fee = entry_fee*1.15
WHERE match_id = 'S01';

-- Cập nhật rank_level của người chơi 'Faker' thành 'Legendary'.
UPDATE Players
SET rank_level = 'Legendary'
WHERE nickname = 'Faker';

-- Xóa tất cả các đơn đăng ký có trạng thái là 'Canceled'
DELETE FROM Registrations
WHERE status = 'Canceled';

-- Thêm ràng buộc cho cột entry_fee trong bảng Matches, đảm bảo lệ phí thi đấu phải lớn hơn hoặc bằng 0
ALTER TABLE Matches
ADD CHECK(entry_fee >= 0);

-- Thiết lập giá trị mặc định cho cột status trong bảng Registrations là 'Pending' nếu người dùng không nhập trạng thái
ALTER TABLE Registrations
MODIFY status VARCHAR(50) DEFAULT 'Pending';  

-- Thêm cột nationality (Quốc tịch) vào bảng Players với kiểu dữ liệu VARCHAR(50) sau khi đã tạo bảng
ALTER TABLE Players 
ADD COLUMN nationality VARCHAR(50);

-- Liệt kê các trò chơi thuộc thể loại 'MOBA'.
SELECT game_name,genre FROM Games
WHERE genre = 'MOBA';

-- Lấy thông tin nickname, email của những người chơi có tên chứa ký tự 'e'
SELECT nickname, email FROM Players
WHERE nickname LIKE '%e%';

-- Hiển thị danh sách các trận đấu gồm match_id, arena_name, start_time, sắp xếp theo start_time giảm dần
SELECT match_id, arena_name, start_time FROM Matches
ORDER BY start_time DESC;

-- Lấy ra 3 trận đấu có lệ phí (entry_fee) thấp nhất
SELECT * FROM Matches
ORDER BY entry_fee ASC
LIMIT 3;

-- Hiển thị game_name, genre từ bảng Games, bỏ qua game đầu tiên và lấy 2 game tiếp theo
SELECT game_name, genre FROM Games
LIMIT 2 OFFSET 1;

-- Giảm 20% lệ phí (entry_fee) cho tất cả các trận đấu diễn ra tại 'Online Server'.
UPDATE Matches
SET entry_fee = entry_fee*0.8
WHERE arena_name = 'Online Server';

-- Chuyển đổi toàn bộ nickname của người chơi trong bảng Players thành chữ in hoa .
SELECT UPPER(nickname) as NICKNAME
FROM Players;

-- Xóa tất cả các trận đấu (Matches) có lệ phí (entry_fee) bằng 0 (nếu có) và đảm bảo các bản ghi liên quan trong bảng Registrations cũng được xử lý (lưu ý về ràng buộc khóa ngoại)
DELETE FROM Registrations
WHERE match_id IN (
	SELECT match_id FROM Matches WHERE entry_fee = 0
);
DELETE FROM Matches  
WHERE entry_fee = 0;

-- Hiển thị danh sách: reg_id, nickname, game_name và team_name của các đơn đăng ký có trạng thái 'Confirmed'
SELECT r.reg_id, p.nickname, g.game_name, r.team_name
FROM Registrations r
JOIN Players p
ON r.player_id = p.player_id
JOIN Matches m
ON r.match_id = m.match_id
JOIN Games g
ON m.game_id = g.game_id
WHERE r.status =  'Confirmed';

-- Liệt kê tất cả trò chơi (Games) và thời gian thi đấu (start_time) tương ứng. Hiển thị cả những game chưa có trận đấu nào được xếp lịch
SELECT g.game_name, m.start_time
FROM Games g
LEFT JOIN Matches m ON g.game_id = m.game_id;

-- Tính tổng số đơn đăng ký theo từng trạng thái (status)
SELECT status, COUNT(*) as total FROM Registrations
GROUP BY status;

-- Lấy thông tin các trận đấu có lệ phí thấp hơn lệ phí trung bình của tất cả các trận
SELECT * FROM Matches
WHERE entry_fee < (SELECT AVG(entry_fee) FROM Matches);

