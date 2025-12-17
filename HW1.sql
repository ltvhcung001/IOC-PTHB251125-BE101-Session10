-- Tạo bảng products với các cột: id, name, price, last_modified
CREATE TABLE products (
    id SERIAL PRIMARY KEY,              
    name VARCHAR(255) NOT NULL,         
    price NUMERIC(15, 2),              
    last_modified TIMESTAMP DEFAULT CURRENT_TIMESTAMP 
);

-- Viết Function update_last_modified() bằng PL/pgSQL để tự động cập nhật last_modified mỗi khi bản ghi được cập nhật
CREATE OR REPLACE FUNCTION update_last_modified()
RETURNS TRIGGER AS $$
BEGIN
    
    NEW.last_modified = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Tạo Trigger trg_update_last_modified gắn với bảng products để gọi Function trước khi thực hiện UPDATE
CREATE TRIGGER trg_update_last_modified
BEFORE UPDATE ON products
FOR EACH ROW
EXECUTE FUNCTION update_last_modified();

-- Thực hành:
-- Chèn dữ liệu mẫu vào bảng products
-- Thử UPDATE giá sản phẩm và kiểm tra xem trường last_modified đã được cập nhật chưa
INSERT INTO products (name, price) VALUES 
('Laptop Dell XPS 13', 25000000),
('Chuột Logitech MX Master', 2500000);

-- Kiểm tra dữ liệu vừa tạo
SELECT * FROM products;

-- Cập nhật giá của sản phẩm có id = 1
UPDATE products 
SET price = 24000000 
WHERE id = 1;

-- Kiểm tra lại bảng để xem cột last_modified có thay đổi không
SELECT * FROM products ORDER BY id;
