DROP SCHEMA IF EXISTS btxs2 CASCADE;
CREATE SCHEMA btxs2;
SET search_path TO btxs2;

CREATE TABLE students (
                          id SERIAL PRIMARY KEY,
                          name VARCHAR(50),
                          major VARCHAR(50)
);

CREATE TABLE books (
                       id SERIAL PRIMARY KEY,
                       title VARCHAR(100),
                       author VARCHAR(50),
                       category VARCHAR(50)
);

CREATE TABLE borrows (
                         id SERIAL PRIMARY KEY,
                         student_id INT REFERENCES students(id),
                         book_id INT REFERENCES books(id),
                         borrow_date DATE,
                         return_date DATE
);

INSERT INTO students (name, major) VALUES
('An', 'CNTT'),
('Bình', 'Toán'),
('Cường', 'CNTT'),
('Dương', 'Vật lý'),
('Em', 'CNTT');

INSERT INTO books (title, author, category) VALUES
('Cấu trúc dữ liệu', 'Nguyễn Văn A', 'CNTT'),
('Toán cao cấp', 'Trần Thị B', 'Toán'),
('Vật lý đại cương', 'Lê Văn C', 'Vật lý'),
('Lập trình Python', 'Nguyễn Văn D', 'CNTT'),
('Cơ sở dữ liệu', 'Trần Thị E', 'CNTT');

INSERT INTO borrows (student_id, book_id, borrow_date, return_date) VALUES
(1,1,'2025-10-01','2025-10-10'),
(2,2,'2025-10-02','2025-10-12'),
(3,4,'2025-10-03',NULL),
(1,5,'2025-10-04',NULL),
(4,3,'2025-10-05','2025-10-15');


--Thêm một bản ghi mượn mới: sinh viên "Em" mượn sách "Cơ sở dữ liệu" ngày 2025-10-20
INSERT INTO borrows(student_id, book_id, borrow_date) VALUES
(5,5,'2025-10-20');

INSERT INTO books(title, author, category) VALUES
('A','B','C');


-- Cập nhật ngày trả sách cho sinh viên "Cường" đã mượn "Lập trình Python" là 2025-10-15
UPDATE borrows
SET return_date = '2025-10-15'
WHERE student_id = 3 AND book_id = 4;

--Xóa tất cả bản ghi mượn của sinh viên có tên bắt đầu bằng chữ "D" mà đã trả sách
DELETE FROM borrows
WHERE borrows.id IN (SELECT b.id FROM borrows b LEFT JOIN students s on s.id = b.student_id
                     WHERE s.name ILIKE 'D%' AND b.return_date IS NOT NULL);

--Liệt kê tên sinh viên, tên sách, ngày mượn, ngày trả của tất cả bản ghi mượn chưa trả (return_date IS NULL), sắp xếp theo ngày mượn tăng dần
SELECT s.name,b2.title,b.borrow_date,b.return_date
FROM students s inner join borrows b on s.id = b.student_id
                inner join books b2 on b2.id = b.book_id
WHERE b.return_date IS NULL
ORDER BY b.borrow_date ASC;

--Liệt kê sinh viên nào đã mượn nhiều hơn 1 sách (GROUP BY + HAVING)
SELECT s.id,s.name, count(b.student_id) as number_of_borrow FROM students s left join borrows b on s.id = b.student_id
GROUP BY s.id
HAVING count(b.student_id) > 1 ;

--Liệt kê các sách thuộc category "CNTT" đang được mượn (JOIN + WHERE)
SELECT DISTINCT b.title,b.category,b.author FROM books b JOIN borrows b1 on b.id = b1.book_id
WHERE b.category = 'CNTT' AND b1.borrow_date < current_date AND b1.return_date IS NULL;

-- Hiển thị 3 sinh viên đầu tiên theo số lượng sách mượn giảm dần (LIMIT/OFFSET)
SELECT s.id,s.name, count(b.student_id) as number_of_borrow FROM students s left join borrows b on s.id = b.student_id
GROUP BY s.id
ORDER BY number_of_borrow DESC
LIMIT 3 OFFSET 0;

