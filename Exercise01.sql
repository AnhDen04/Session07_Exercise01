CREATE TABLE book (
    book_id SERIAL PRIMARY KEY ,
    title VARCHAR(255),
    author VARCHAR(100),
    genre VARCHAR(50),
    price DECIMAL(10,2),
    description TEXT,
    created_at TIMESTAMP DEFAULT current_timestamp
);

INSERT INTO book (title, author, genre, price, description)
SELECT
    -- Tạo tên sách tự động (VD: Sách số 1, Sách số 2...)
    'Sách số ' || seq,

    -- Chọn ngẫu nhiên 1 trong 5 tác giả (cố tình đưa J.K. Rowling vào để test ILIKE)
    (ARRAY['J.K. Rowling', 'George R.R. Martin', 'Stephen King', 'Dan Brown', 'Agatha Christie'])[floor(random() * 5 + 1)],

    -- Chọn ngẫu nhiên 1 trong 5 thể loại (cố tình đưa Fantasy vào để test =)
    (ARRAY['Fantasy', 'Sci-Fi', 'Horror', 'Mystery', 'Romance'])[floor(random() * 5 + 1)],

    -- Tạo giá tiền ngẫu nhiên từ 10.00 đến 110.00
    ROUND((random() * 100 + 10)::numeric, 2),

    -- Tạo mô tả tự động
    'Đây là nội dung mô tả chi tiết cho cuốn sách số ' || seq
FROM generate_series(1, 500000) AS seq;

-- Trước khi tạo index Execution Time : 570.934 ms
EXPLAIN ANALYZE SELECT * FROM book WHERE genre = 'Fantasy';
EXPLAIN ANALYZE SELECT * FROM book WHERE author ILIKE '%Rowling%';

-- B-tree cho genner
CREATE INDEX idx_book_genre ON book(genre);
--GIN
CREATE INDEX idx_book_desc_gin ON book USING GIN (to_tsvector('english', description));

-- So sánh sau khi index Execution Time: 21.972 ms
EXPLAIN ANALYZE SELECT * FROM book WHERE genre = 'Fantasy';

--4. Tạo Clustered Index bằng lệnh CLUSTER và kiểm tra hiệu suất
CLUSTER book USING idx_book_genre;
