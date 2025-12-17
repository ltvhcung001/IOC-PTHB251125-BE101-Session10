CREATE TABLE employees (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    position VARCHAR(100),
    salary NUMERIC(15, 2)
);

CREATE TABLE employees_log (
    log_id SERIAL PRIMARY KEY,
    employee_id INT,                
    operation VARCHAR(10),         
    old_data TEXT,                
    new_data TEXT,                 
    change_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP 
);

-- 2. Viết Function Trigger bằng PL/pgSQL
CREATE OR REPLACE FUNCTION log_employee_changes()
RETURNS TRIGGER AS $$
BEGIN
    IF (TG_OP = 'INSERT') THEN
        INSERT INTO employees_log (employee_id, operation, new_data)
        VALUES (NEW.id, 'INSERT', ROW_TO_JSON(NEW)::TEXT);
        RETURN NEW;

    ELSIF (TG_OP = 'UPDATE') THEN
        INSERT INTO employees_log (employee_id, operation, old_data, new_data)
        VALUES (NEW.id, 'UPDATE', ROW_TO_JSON(OLD)::TEXT, ROW_TO_JSON(NEW)::TEXT);
        RETURN NEW;
    
    ELSIF (TG_OP = 'DELETE') THEN
        INSERT INTO employees_log (employee_id, operation, old_data)
        VALUES (OLD.id, 'DELETE', ROW_TO_JSON(OLD)::TEXT);
        RETURN OLD;
    END IF;
    
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- 3. Tạo Trigger gắn với bảng employees
CREATE TRIGGER trg_employee_audit
AFTER INSERT OR UPDATE OR DELETE ON employees
FOR EACH ROW
EXECUTE FUNCTION log_employee_changes();

-- 4. Thực hành: chèn, cập nhật và xóa dữ liệu nhân viên, kiểm tra log có chính xác không
INSERT INTO employees (name, position, salary) 
VALUES ('Trần Thị B', 'Developer', 15000000);
SELECT * FROM employees_log;

UPDATE employees 
SET salary = 18000000 
WHERE name = 'Trần Thị B';
SELECT * FROM employees_log;

DELETE FROM employees 
WHERE name = 'Trần Thị B';
SELECT * FROM employees_log;
