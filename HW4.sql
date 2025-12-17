CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    stock INT NOT NULL DEFAULT 0
);

CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    product_id INT REFERENCES products(id),
    quantity INT NOT NULL
);

-- Function Trigger bằng PL/pgSQL để tự động cập nhật tồn kho
CREATE OR REPLACE FUNCTION update_inventory()
RETURNS TRIGGER AS $$
BEGIN
    -- Trường hợp 1: Có đơn hàng MỚI (INSERT) -> Trừ kho
    IF (TG_OP = 'INSERT') THEN
        UPDATE products
        SET stock = stock - NEW.quantity
        WHERE id = NEW.product_id;
        RETURN NEW;

    -- Trường hợp 2: Đơn hàng bị XÓA (DELETE) -> Trả lại kho
    ELSIF (TG_OP = 'DELETE') THEN
        UPDATE products
        SET stock = stock + OLD.quantity
        WHERE id = OLD.product_id;
        RETURN OLD;

    -- Trường hợp 3: Đơn hàng được CẬP NHẬT (UPDATE)
    ELSIF (TG_OP = 'UPDATE') THEN
        UPDATE products
        SET stock = stock + OLD.quantity
        WHERE id = OLD.product_id;

        UPDATE products
        SET stock = stock - NEW.quantity
        WHERE id = NEW.product_id;
        RETURN NEW;
    END IF;
    
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- Tạo Trigger gắn với bảng orders
CREATE TRIGGER trg_inventory_control
AFTER INSERT OR UPDATE OR DELETE ON orders
FOR EACH ROW
EXECUTE FUNCTION update_inventory();

-- Thực hành insert/update/delete đơn hàng và kiểm tra tồn kho products
INSERT INTO products (name, stock) VALUES ('iPhone 15', 100);
SELECT * FROM products;

INSERT INTO orders (product_id, quantity) VALUES (1, 10);
SELECT * FROM products WHERE id = 1;

UPDATE orders SET quantity = 15 WHERE id = 1;
SELECT * FROM products WHERE id = 1;

DELETE FROM orders WHERE id = 1;
SELECT * FROM products WHERE id = 1;
