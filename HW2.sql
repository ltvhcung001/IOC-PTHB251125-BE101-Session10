CREATE TABLE customers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    credit_limit NUMERIC(15, 2) NOT NULL
);

CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customers(id), -- Khóa ngoại trỏ về customers
    order_amount NUMERIC(15, 2) NOT NULL
);

-- Viết Function check_credit_limit() để kiểm tra tổng giá trị đơn hàng của khách hàng trước khi insert đơn mới. Nếu vượt hạn mức, raise exception
CREATE OR REPLACE FUNCTION check_credit_limit()
RETURNS TRIGGER AS $$
DECLARE
    current_limit NUMERIC;
    total_spent NUMERIC;
BEGIN
    SELECT credit_limit INTO current_limit
    FROM customers
    WHERE id = NEW.customer_id;

    SELECT COALESCE(SUM(order_amount), 0) INTO total_spent
    FROM orders
    WHERE customer_id = NEW.customer_id;

    IF (total_spent + NEW.order_amount) > current_limit THEN
        RAISE EXCEPTION 'Không thể thêm đơn hàng %. Tổng chi tiêu (%) vượt quá hạn mức (%)', 
        NEW.order_amount, (total_spent + NEW.order_amount), current_limit;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Tạo Trigger trg_check_credit gắn với bảng orders để gọi Function trước khi insert
CREATE TRIGGER trg_check_credit
BEFORE INSERT ON orders
FOR EACH ROW
EXECUTE FUNCTION check_credit_limit();

-- Thực hành:
-- Chèn dữ liệu mẫu vào customers
INSERT INTO customers (name, credit_limit) 
VALUES ('Nguyễn Văn A', 10000000); 

-- Thử insert các đơn hàng, bao gồm cả trường hợp vượt hạn mức
-- Kiểm tra Trigger có ngăn chặn insert khi vượt hạn mức không
-- TH1: hợp lệ (9 triệu)
INSERT INTO orders (customer_id, order_amount) VALUES (1, 4000000);
INSERT INTO orders (customer_id, order_amount) VALUES (1, 5000000);

-- TH2: không hợp lệ, trigger báo lỗi (11 triệu -> lỗi)
INSERT INTO orders (customer_id, order_amount) VALUES (1, 2000000);

