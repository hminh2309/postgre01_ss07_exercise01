CREATE TABLE book (
book_id SERIAL PRIMARY KEY,
title VARCHAR(255),
author VARCHAR(100),
genre VARCHAR(50),
price DECIMAL(10,2),
description TEXT,
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
INSERT INTO book (title, author, genre, price, description)
SELECT
    'Book ' || i,
    CASE WHEN i % 1000 = 0 THEN 'J.K. Rowling' ELSE 'Author ' || (i % 100) END,
    CASE WHEN i % 5 = 0 THEN 'Fantasy' ELSE 'Sci-Fi' END,
    (random() * 100)::DECIMAL(10,2),
    'Description for book ' || i
FROM generate_series(1, 500000) AS i;
EXPLAIN ANALYZE SELECT * FROM book WHERE author ILIKE '%Rowling%';
EXPLAIN ANALYZE SELECT * FROM book WHERE genre = 'Fantasy';
--yêu cầu 3a:
CREATE INDEX idx_book_genre ON book USING btree (genre);
--Yêu cầu 3b:
CREATE EXTENSION IF NOT EXISTS pg_trgm;
CREATE INDEX idx_book_author_trgm ON book USING gin (author gin_trgm_ops);
--yêu cầu 3c:
CREATE INDEX idx_book_description_gin ON book USING gin (to_tsvector('english', description));

EXPLAIN ANALYZE SELECT * FROM book WHERE author ILIKE '%Rowling%';
EXPLAIN ANALYZE SELECT * FROM book WHERE genre = 'Fantasy';
EXPLAIN ANALYZE SELECT * FROM book WHERE to_tsvector('english', description) @@ to_tsquery('english', 'Description');
-- Yêu cầu 4:
CLUSTER book USING idx_book_genre;
EXPLAIN ANALYZE SELECT * FROM book WHERE genre = 'Fantasy';