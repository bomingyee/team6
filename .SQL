-- ============================================================
-- Supabase PostgreSQL 교육용 샘플 DB 세팅 스크립트
-- 구성:
--   1) edu_hr      : HR형 인사/부서/직무 샘플 스키마
--   2) edu_co      : CO형 고객/상품/주문 샘플 스키마
--   3) edu_finance : 금융 데이터 분석 샘플 스키마
--
-- 사용 위치:
--   Supabase Dashboard → SQL Editor → New Query → 전체 붙여넣기 → Run
--
-- 주의:
--   - 기존 edu_hr, edu_co, edu_finance 스키마가 있으면 삭제 후 다시 만듭니다.
--   - 초급 SQL 실습용이므로 RLS는 활성화하지 않습니다.
--   - 웹 API로 노출하려면 Supabase Settings → API → Exposed schemas 설정과 RLS 정책이 필요합니다.
-- ============================================================

DROP SCHEMA IF EXISTS edu_finance CASCADE;
DROP SCHEMA IF EXISTS edu_co CASCADE;
DROP SCHEMA IF EXISTS edu_hr CASCADE;

CREATE SCHEMA edu_hr;
CREATE SCHEMA edu_co;
CREATE SCHEMA edu_finance;

-- ============================================================
-- 1. edu_hr: HR형 샘플 스키마
-- ============================================================

CREATE TABLE edu_hr.regions (
    region_id INTEGER PRIMARY KEY,
    region_name TEXT NOT NULL
);

CREATE TABLE edu_hr.countries (
    country_id CHAR(2) PRIMARY KEY,
    country_name TEXT NOT NULL,
    region_id INTEGER NOT NULL REFERENCES edu_hr.regions(region_id)
);

CREATE TABLE edu_hr.locations (
    location_id INTEGER PRIMARY KEY,
    street_address TEXT,
    postal_code TEXT,
    city TEXT NOT NULL,
    state_province TEXT,
    country_id CHAR(2) NOT NULL REFERENCES edu_hr.countries(country_id)
);

CREATE TABLE edu_hr.departments (
    department_id INTEGER PRIMARY KEY,
    department_name TEXT NOT NULL,
    manager_id INTEGER,
    location_id INTEGER REFERENCES edu_hr.locations(location_id)
);

CREATE TABLE edu_hr.jobs (
    job_id TEXT PRIMARY KEY,
    job_title TEXT NOT NULL,
    min_salary NUMERIC(10, 2),
    max_salary NUMERIC(10, 2)
);

CREATE TABLE edu_hr.employees (
    employee_id INTEGER PRIMARY KEY,
    first_name TEXT,
    last_name TEXT NOT NULL,
    email TEXT UNIQUE NOT NULL,
    phone_number TEXT,
    hire_date DATE NOT NULL,
    job_id TEXT NOT NULL REFERENCES edu_hr.jobs(job_id),
    salary NUMERIC(10, 2) NOT NULL,
    commission_pct NUMERIC(4, 2),
    manager_id INTEGER,
    department_id INTEGER REFERENCES edu_hr.departments(department_id)
);

ALTER TABLE edu_hr.employees
ADD CONSTRAINT fk_employees_manager
FOREIGN KEY (manager_id)
REFERENCES edu_hr.employees(employee_id);

ALTER TABLE edu_hr.departments
ADD CONSTRAINT fk_departments_manager
FOREIGN KEY (manager_id)
REFERENCES edu_hr.employees(employee_id);

CREATE TABLE edu_hr.job_history (
    employee_id INTEGER NOT NULL REFERENCES edu_hr.employees(employee_id),
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    job_id TEXT NOT NULL REFERENCES edu_hr.jobs(job_id),
    department_id INTEGER REFERENCES edu_hr.departments(department_id),
    PRIMARY KEY (employee_id, start_date)
);

INSERT INTO edu_hr.regions VALUES
(1, 'Europe'), (2, 'Americas'), (3, 'Asia'), (4, 'Middle East and Africa');

INSERT INTO edu_hr.countries VALUES
('US', 'United States', 2),
('CA', 'Canada', 2),
('KR', 'South Korea', 3),
('JP', 'Japan', 3),
('UK', 'United Kingdom', 1),
('DE', 'Germany', 1);

INSERT INTO edu_hr.locations VALUES
(1000, '1297 Via Cola di Rie', '00989', 'Rome', NULL, 'DE'),
(1100, '93091 Calle della Testa', '10934', 'Venice', NULL, 'DE'),
(1200, '2017 Shinjuku-ku', '1689', 'Tokyo', 'Tokyo', 'JP'),
(1300, '200 Gangnam-daero', '06236', 'Seoul', 'Seoul', 'KR'),
(1400, '2014 Jabberwocky Rd', '26192', 'Southlake', 'Texas', 'US'),
(1500, '2011 Interiors Blvd', '99236', 'South San Francisco', 'California', 'US'),
(1600, '8204 Arthur St', 'M5V 2L7', 'Toronto', 'Ontario', 'CA'),
(1700, '2004 Charade Rd', '98199', 'Seattle', 'Washington', 'US'),
(1800, '147 Spadina Ave', 'M5V 2L7', 'London', NULL, 'UK');

INSERT INTO edu_hr.jobs VALUES
('AD_PRES', 'President', 20000, 40000),
('AD_VP', 'Administration Vice President', 15000, 30000),
('IT_PROG', 'Programmer', 4000, 12000),
('FI_MGR', 'Finance Manager', 8200, 16000),
('FI_ACCOUNT', 'Accountant', 4200, 9000),
('SA_MAN', 'Sales Manager', 10000, 20000),
('SA_REP', 'Sales Representative', 6000, 12000),
('MK_MAN', 'Marketing Manager', 9000, 15000),
('MK_REP', 'Marketing Representative', 4000, 9000),
('HR_REP', 'Human Resources Representative', 4000, 9000),
('ST_MAN', 'Stock Manager', 5500, 8500),
('ST_CLERK', 'Stock Clerk', 2000, 5000);

INSERT INTO edu_hr.departments (department_id, department_name, manager_id, location_id) VALUES
(10, 'Administration', NULL, 1700),
(20, 'Marketing', NULL, 1800),
(30, 'Purchasing', NULL, 1700),
(40, 'Human Resources', NULL, 1300),
(50, 'Shipping', NULL, 1500),
(60, 'IT', NULL, 1400),
(70, 'Public Relations', NULL, 1600),
(80, 'Sales', NULL, 1300),
(90, 'Executive', NULL, 1700),
(100, 'Finance', NULL, 1700);

INSERT INTO edu_hr.employees VALUES
(100, 'Steven', 'King', 'SKING', '515.123.4567', '2017-06-17', 'AD_PRES', 24000, NULL, NULL, 90),
(101, 'Neena', 'Kochhar', 'NKOCHHAR', '515.123.4568', '2019-09-21', 'AD_VP', 17000, NULL, 100, 90),
(102, 'Lex', 'De Haan', 'LDEHAAN', '515.123.4569', '2020-01-13', 'AD_VP', 17000, NULL, 100, 90),
(103, 'Alexander', 'Hunold', 'AHUNOLD', '590.423.4567', '2021-01-03', 'IT_PROG', 9000, NULL, 102, 60),
(104, 'Bruce', 'Ernst', 'BERNST', '590.423.4568', '2021-05-21', 'IT_PROG', 6000, NULL, 103, 60),
(105, 'David', 'Austin', 'DAUSTIN', '590.423.4569', '2022-06-25', 'IT_PROG', 4800, NULL, 103, 60),
(106, 'Valli', 'Pataballa', 'VPATABAL', '590.423.4560', '2022-02-05', 'IT_PROG', 4800, NULL, 103, 60),
(107, 'Diana', 'Lorentz', 'DLORENTZ', '590.423.5567', '2023-02-07', 'IT_PROG', 4200, NULL, 103, 60),
(108, 'Nancy', 'Greenberg', 'NGREENBE', '515.124.4569', '2020-08-17', 'FI_MGR', 12000, NULL, 101, 100),
(109, 'Daniel', 'Faviet', 'DFAVIET', '515.124.4169', '2020-08-16', 'FI_ACCOUNT', 9000, NULL, 108, 100),
(110, 'John', 'Chen', 'JCHEN', '515.124.4269', '2021-09-28', 'FI_ACCOUNT', 8200, NULL, 108, 100),
(111, 'Ismael', 'Sciarra', 'ISCIARRA', '515.124.4369', '2021-09-30', 'FI_ACCOUNT', 7700, NULL, 108, 100),
(112, 'Jose', 'Urman', 'JURMAN', '515.124.4469', '2022-03-07', 'FI_ACCOUNT', 7800, NULL, 108, 100),
(113, 'Luis', 'Popp', 'LPOPP', '515.124.4567', '2022-12-07', 'FI_ACCOUNT', 6900, NULL, 108, 100),
(114, 'Den', 'Raphaely', 'DRAPHEAL', '515.127.4561', '2021-12-07', 'ST_MAN', 8000, NULL, 100, 30),
(115, 'Alexander', 'Khoo', 'AKHOO', '515.127.4562', '2022-05-18', 'ST_CLERK', 3100, NULL, 114, 30),
(116, 'Shelli', 'Baida', 'SBAIDA', '515.127.4563', '2022-12-24', 'ST_CLERK', 2900, NULL, 114, 30),
(117, 'Sigal', 'Tobias', 'STOBIAS', '515.127.4564', '2023-07-24', 'ST_CLERK', 2800, NULL, 114, 30),
(118, 'Guy', 'Himuro', 'GHIMURO', '515.127.4565', '2023-11-15', 'ST_CLERK', 2600, NULL, 114, 30),
(119, 'Karen', 'Colmenares', 'KCOLMENA', '515.127.4566', '2024-08-10', 'ST_CLERK', 2500, NULL, 114, 30),
(145, 'John', 'Russell', 'JRUSSEL', '011.44.1344.429268', '2020-10-01', 'SA_MAN', 14000, 0.40, 100, 80),
(146, 'Karen', 'Partners', 'KPARTNER', '011.44.1344.467268', '2021-01-05', 'SA_MAN', 13500, 0.30, 100, 80),
(150, 'Peter', 'Tucker', 'PTUCKER', '011.44.1344.129268', '2022-01-30', 'SA_REP', 10000, 0.30, 145, 80),
(151, 'David', 'Bernstein', 'DBERNSTE', '011.44.1344.345268', '2022-03-24', 'SA_REP', 9500, 0.25, 145, 80),
(152, 'Peter', 'Hall', 'PHALL', '011.44.1344.478968', '2022-08-20', 'SA_REP', 9000, 0.25, 145, 80),
(153, 'Christopher', 'Olsen', 'COLSEN', '011.44.1344.498718', '2023-03-30', 'SA_REP', 8000, 0.20, 146, 80),
(154, 'Nanette', 'Cambrault', 'NCAMBRAU', '011.44.1344.987668', '2023-12-09', 'SA_REP', 7500, 0.20, 146, 80),
(155, 'Oliver', 'Tuvault', 'OTUVAULT', '011.44.1344.486508', '2024-11-23', 'SA_REP', 7000, 0.15, 146, 80),
(201, 'Michael', 'Hartstein', 'MHARTSTE', '515.123.5555', '2021-02-17', 'MK_MAN', 13000, NULL, 100, 20),
(202, 'Pat', 'Fay', 'PFAY', '603.123.6666', '2022-08-17', 'MK_REP', 6000, NULL, 201, 20),
(203, 'Susan', 'Mavris', 'SMAVRIS', '515.123.7777', '2022-06-07', 'HR_REP', 6500, NULL, 101, 40);

UPDATE edu_hr.departments SET manager_id = 201 WHERE department_id = 20;
UPDATE edu_hr.departments SET manager_id = 114 WHERE department_id = 30;
UPDATE edu_hr.departments SET manager_id = 203 WHERE department_id = 40;
UPDATE edu_hr.departments SET manager_id = 103 WHERE department_id = 60;
UPDATE edu_hr.departments SET manager_id = 145 WHERE department_id = 80;
UPDATE edu_hr.departments SET manager_id = 100 WHERE department_id = 90;
UPDATE edu_hr.departments SET manager_id = 108 WHERE department_id = 100;

INSERT INTO edu_hr.job_history VALUES
(102, '2018-01-13', '2019-07-24', 'IT_PROG', 60),
(101, '2017-09-21', '2019-10-27', 'FI_ACCOUNT', 100),
(114, '2019-03-24', '2021-12-31', 'ST_CLERK', 30),
(201, '2019-02-17', '2021-02-16', 'MK_REP', 20);

CREATE VIEW edu_hr.v_employee_detail AS
SELECT
    e.employee_id,
    e.first_name,
    e.last_name,
    e.email,
    e.hire_date,
    e.salary,
    j.job_title,
    d.department_name,
    l.city,
    c.country_name,
    r.region_name,
    m.last_name AS manager_last_name
FROM edu_hr.employees e
JOIN edu_hr.jobs j ON e.job_id = j.job_id
LEFT JOIN edu_hr.departments d ON e.department_id = d.department_id
LEFT JOIN edu_hr.locations l ON d.location_id = l.location_id
LEFT JOIN edu_hr.countries c ON l.country_id = c.country_id
LEFT JOIN edu_hr.regions r ON c.region_id = r.region_id
LEFT JOIN edu_hr.employees m ON e.manager_id = m.employee_id;

-- ============================================================
-- 2. edu_co: CO형 고객/상품/주문 샘플 스키마
-- ============================================================

CREATE TABLE edu_co.customers (
    customer_id BIGSERIAL PRIMARY KEY,
    customer_name TEXT NOT NULL,
    email TEXT UNIQUE NOT NULL,
    phone TEXT,
    city TEXT,
    signup_date DATE DEFAULT CURRENT_DATE
);

CREATE TABLE edu_co.product_categories (
    category_id BIGSERIAL PRIMARY KEY,
    category_name TEXT NOT NULL
);

CREATE TABLE edu_co.products (
    product_id BIGSERIAL PRIMARY KEY,
    product_name TEXT NOT NULL,
    category_id BIGINT REFERENCES edu_co.product_categories(category_id),
    list_price NUMERIC(12, 2) NOT NULL,
    status TEXT DEFAULT 'ACTIVE'
);

CREATE TABLE edu_co.inventory (
    product_id BIGINT PRIMARY KEY REFERENCES edu_co.products(product_id),
    quantity INTEGER NOT NULL DEFAULT 0,
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE edu_co.orders (
    order_id BIGSERIAL PRIMARY KEY,
    customer_id BIGINT NOT NULL REFERENCES edu_co.customers(customer_id),
    order_date DATE NOT NULL,
    order_status TEXT NOT NULL,
    payment_method TEXT,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE edu_co.order_items (
    order_item_id BIGSERIAL PRIMARY KEY,
    order_id BIGINT NOT NULL REFERENCES edu_co.orders(order_id),
    product_id BIGINT NOT NULL REFERENCES edu_co.products(product_id),
    quantity INTEGER NOT NULL,
    unit_price NUMERIC(12, 2) NOT NULL,
    discount_rate NUMERIC(5, 2) DEFAULT 0,
    CHECK (quantity > 0),
    CHECK (discount_rate >= 0 AND discount_rate <= 1)
);

CREATE TABLE edu_co.promotions (
    promotion_id BIGSERIAL PRIMARY KEY,
    promotion_name TEXT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    discount_rate NUMERIC(5, 2) NOT NULL,
    CHECK (discount_rate >= 0 AND discount_rate <= 1)
);

INSERT INTO edu_co.customers (customer_name, email, phone, city, signup_date) VALUES
('김민준', 'minjun@example.com', '010-1111-1111', 'Seoul', '2025-01-03'),
('이서연', 'seoyeon@example.com', '010-2222-2222', 'Busan', '2025-01-08'),
('박도윤', 'doyoon@example.com', '010-3333-3333', 'Daegu', '2025-02-14'),
('최하은', 'haeun@example.com', '010-4444-4444', 'Incheon', '2025-02-20'),
('정지호', 'jiho@example.com', '010-5555-5555', 'Daejeon', '2025-03-11'),
('강서아', 'seoa@example.com', '010-6666-6666', 'Gwangju', '2025-03-19'),
('윤시우', 'siwoo@example.com', '010-7777-7777', 'Seoul', '2025-04-05'),
('한유진', 'yujin@example.com', '010-8888-8888', 'Jeju', '2025-04-25');

INSERT INTO edu_co.product_categories (category_name) VALUES
('Notebook'), ('Tablet'), ('Accessory'), ('Book'), ('Online Course');

INSERT INTO edu_co.products (product_name, category_id, list_price, status) VALUES
('Data Analysis Notebook 14', 1, 1250000, 'ACTIVE'),
('AI Learning Tablet', 2, 690000, 'ACTIVE'),
('USB-C Hub', 3, 59000, 'ACTIVE'),
('SQL Practice Book', 4, 28000, 'ACTIVE'),
('Python Basic Course', 5, 150000, 'ACTIVE'),
('PostgreSQL Project Course', 5, 220000, 'ACTIVE'),
('Wireless Mouse', 3, 35000, 'ACTIVE'),
('Data Visualization Book', 4, 32000, 'ACTIVE');

INSERT INTO edu_co.inventory (product_id, quantity) VALUES
(1, 15), (2, 20), (3, 100), (4, 80), (5, 999), (6, 999), (7, 120), (8, 75);

INSERT INTO edu_co.orders (customer_id, order_date, order_status, payment_method) VALUES
(1, '2026-01-02', 'PAID', 'CARD'),
(2, '2026-01-03', 'PAID', 'CARD'),
(3, '2026-01-05', 'CANCELLED', 'BANK_TRANSFER'),
(1, '2026-01-08', 'PAID', 'CARD'),
(4, '2026-01-12', 'PAID', 'KAKAO_PAY'),
(5, '2026-01-15', 'SHIPPED', 'CARD'),
(6, '2026-01-18', 'PAID', 'NAVER_PAY'),
(7, '2026-01-21', 'PAID', 'CARD'),
(8, '2026-01-24', 'SHIPPED', 'BANK_TRANSFER'),
(2, '2026-01-29', 'PAID', 'KAKAO_PAY');

INSERT INTO edu_co.order_items (order_id, product_id, quantity, unit_price, discount_rate) VALUES
(1, 5, 1, 150000, 0.10),
(1, 4, 1, 28000, 0.00),
(2, 1, 1, 1250000, 0.05),
(2, 3, 2, 59000, 0.00),
(3, 2, 1, 690000, 0.00),
(4, 6, 1, 220000, 0.15),
(5, 8, 2, 32000, 0.00),
(5, 7, 1, 35000, 0.00),
(6, 1, 1, 1250000, 0.08),
(6, 6, 1, 220000, 0.10),
(7, 5, 2, 150000, 0.20),
(8, 3, 3, 59000, 0.00),
(8, 7, 2, 35000, 0.00),
(9, 4, 3, 28000, 0.05),
(10, 2, 1, 690000, 0.07),
(10, 5, 1, 150000, 0.10);

INSERT INTO edu_co.promotions (promotion_name, start_date, end_date, discount_rate) VALUES
('New Year SQL Event', '2026-01-01', '2026-01-15', 0.10),
('Python Starter Week', '2026-01-16', '2026-01-31', 0.15),
('Data Course Bundle', '2026-02-01', '2026-02-28', 0.20);

CREATE VIEW edu_co.v_order_summary AS
SELECT
    o.order_id,
    o.order_date,
    o.order_status,
    o.payment_method,
    c.customer_name,
    c.city,
    SUM(oi.quantity * oi.unit_price * (1 - oi.discount_rate)) AS order_amount,
    COUNT(oi.order_item_id) AS item_count
FROM edu_co.orders o
JOIN edu_co.customers c ON o.customer_id = c.customer_id
JOIN edu_co.order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id, o.order_date, o.order_status, o.payment_method, c.customer_name, c.city;

-- ============================================================
-- 3. edu_finance: 금융 데이터 분석 샘플 스키마
-- ============================================================

CREATE TABLE edu_finance.stocks (
    stock_code TEXT PRIMARY KEY,
    stock_name TEXT NOT NULL,
    market TEXT NOT NULL,
    sector TEXT,
    listed_date DATE,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE edu_finance.stock_prices (
    price_id BIGSERIAL PRIMARY KEY,
    stock_code TEXT NOT NULL REFERENCES edu_finance.stocks(stock_code),
    trade_date DATE NOT NULL,
    open_price NUMERIC(12, 2),
    high_price NUMERIC(12, 2),
    low_price NUMERIC(12, 2),
    close_price NUMERIC(12, 2) NOT NULL,
    volume BIGINT,
    created_at TIMESTAMP DEFAULT NOW(),
    UNIQUE (stock_code, trade_date)
);

CREATE TABLE edu_finance.stock_analysis_results (
    result_id BIGSERIAL PRIMARY KEY,
    stock_code TEXT NOT NULL REFERENCES edu_finance.stocks(stock_code),
    trade_date DATE NOT NULL,
    close_price NUMERIC(12, 2),
    return_rate NUMERIC(12, 6),
    ma_5 NUMERIC(12, 2),
    ma_20 NUMERIC(12, 2),
    volatility_5 NUMERIC(12, 6),
    risk_level TEXT,
    analysis_date DATE DEFAULT CURRENT_DATE,
    created_at TIMESTAMP DEFAULT NOW(),
    UNIQUE (stock_code, trade_date)
);

CREATE TABLE edu_finance.watchlist (
    watch_id BIGSERIAL PRIMARY KEY,
    stock_code TEXT NOT NULL REFERENCES edu_finance.stocks(stock_code),
    memo TEXT,
    created_at TIMESTAMP DEFAULT NOW()
);

INSERT INTO edu_finance.stocks (stock_code, stock_name, market, sector, listed_date) VALUES
('005930', 'Samsung Electronics', 'KOSPI', 'Semiconductor', '1975-06-11'),
('000660', 'SK Hynix', 'KOSPI', 'Semiconductor', '1996-12-26'),
('035420', 'NAVER', 'KOSPI', 'Internet', '2008-11-28'),
('035720', 'Kakao', 'KOSPI', 'Internet', '2017-07-10'),
('051910', 'LG Chem', 'KOSPI', 'Chemical', '2001-04-25');

INSERT INTO edu_finance.stock_prices
(stock_code, trade_date, open_price, high_price, low_price, close_price, volume)
VALUES
('005930', '2026-01-02', 72000, 73500, 71800, 73000, 15400000),
('005930', '2026-01-03', 73100, 74000, 72800, 73600, 13200000),
('005930', '2026-01-04', 73600, 73800, 72000, 72200, 16500000),
('005930', '2026-01-05', 72200, 72900, 71000, 71800, 14200000),
('005930', '2026-01-06', 71900, 73100, 71600, 72800, 13800000),
('005930', '2026-01-07', 72900, 74200, 72700, 73900, 15100000),
('005930', '2026-01-08', 74000, 74500, 73300, 73500, 14800000),
('005930', '2026-01-09', 73500, 74700, 73100, 74400, 15600000),
('005930', '2026-01-10', 74400, 75100, 73900, 74800, 16100000),
('005930', '2026-01-11', 74800, 75200, 74000, 74200, 14900000),
('000660', '2026-01-02', 132000, 136000, 131000, 135000, 7800000),
('000660', '2026-01-03', 135500, 138000, 134000, 137000, 6900000),
('000660', '2026-01-04', 137000, 137500, 132000, 133500, 8300000),
('000660', '2026-01-05', 133000, 134500, 130500, 132000, 8100000),
('000660', '2026-01-06', 132500, 136000, 132000, 135500, 7600000),
('000660', '2026-01-07', 135500, 139000, 134500, 138500, 7900000),
('000660', '2026-01-08', 138000, 140000, 136500, 137500, 7200000),
('000660', '2026-01-09', 137500, 142000, 137000, 141000, 8700000),
('000660', '2026-01-10', 141000, 143500, 139000, 140000, 8500000),
('000660', '2026-01-11', 140000, 144000, 139500, 143000, 9000000),
('035420', '2026-01-02', 210000, 214000, 208000, 213000, 1200000),
('035420', '2026-01-03', 213000, 216000, 211000, 215000, 1100000),
('035420', '2026-01-04', 215000, 217000, 209000, 210000, 1450000),
('035420', '2026-01-05', 210000, 212000, 207000, 208000, 1320000),
('035420', '2026-01-06', 208000, 213000, 207000, 212000, 1250000),
('035420', '2026-01-07', 212000, 218000, 211000, 217000, 1500000),
('035420', '2026-01-08', 217000, 219000, 213000, 214000, 1380000),
('035420', '2026-01-09', 214000, 216000, 210000, 211000, 1420000),
('035420', '2026-01-10', 211000, 215000, 209000, 214000, 1280000),
('035420', '2026-01-11', 214000, 220000, 213000, 219000, 1520000);

INSERT INTO edu_finance.watchlist (stock_code, memo) VALUES
('005930', 'Core semiconductor stock'),
('000660', 'Memory cycle monitoring'),
('035420', 'Platform business watch');

CREATE VIEW edu_finance.v_daily_return AS
SELECT
    stock_code,
    trade_date,
    close_price,
    LAG(close_price) OVER (
        PARTITION BY stock_code
        ORDER BY trade_date
    ) AS prev_close_price,
    ROUND(
        (
            (close_price - LAG(close_price) OVER (
                PARTITION BY stock_code
                ORDER BY trade_date
            ))
            / NULLIF(LAG(close_price) OVER (
                PARTITION BY stock_code
                ORDER BY trade_date
            ), 0)
        )::numeric,
        6
    ) AS return_rate
FROM edu_finance.stock_prices;

CREATE VIEW edu_finance.v_stock_price_with_ma AS
SELECT
    p.stock_code,
    s.stock_name,
    s.market,
    s.sector,
    p.trade_date,
    p.close_price,
    ROUND(
        AVG(p.close_price) OVER (
            PARTITION BY p.stock_code
            ORDER BY p.trade_date
            ROWS BETWEEN 4 PRECEDING AND CURRENT ROW
        ),
        2
    ) AS ma_5,
    ROUND(
        AVG(p.close_price) OVER (
            PARTITION BY p.stock_code
            ORDER BY p.trade_date
            ROWS BETWEEN 19 PRECEDING AND CURRENT ROW
        ),
        2
    ) AS ma_20
FROM edu_finance.stock_prices p
JOIN edu_finance.stocks s ON p.stock_code = s.stock_code;

-- API 조회용 기본 GRANT. SQL Editor 실습만 할 경우 필수는 아님.
GRANT USAGE ON SCHEMA edu_hr TO anon, authenticated;
GRANT USAGE ON SCHEMA edu_co TO anon, authenticated;
GRANT USAGE ON SCHEMA edu_finance TO anon, authenticated;

GRANT SELECT ON ALL TABLES IN SCHEMA edu_hr TO anon, authenticated;
GRANT SELECT ON ALL TABLES IN SCHEMA edu_co TO anon, authenticated;
GRANT SELECT ON ALL TABLES IN SCHEMA edu_finance TO anon, authenticated;

GRANT SELECT ON ALL SEQUENCES IN SCHEMA edu_hr TO anon, authenticated;
GRANT SELECT ON ALL SEQUENCES IN SCHEMA edu_co TO anon, authenticated;
GRANT SELECT ON ALL SEQUENCES IN SCHEMA edu_finance TO anon, authenticated;

-- 세팅 확인용 쿼리
SELECT 'edu_hr.employees' AS table_name, COUNT(*) AS row_count FROM edu_hr.employees
UNION ALL
SELECT 'edu_co.orders', COUNT(*) FROM edu_co.orders
UNION ALL
SELECT 'edu_finance.stock_prices', COUNT(*) FROM edu_finance.stock_prices;

-- ============================================================
-- 수업용 예제 쿼리 모음
-- 필요할 때 아래 쿼리만 따로 실행하세요.
-- ============================================================

-- HR 1) 전체 직원 조회
-- SELECT * FROM edu_hr.employees;

-- HR 2) 부서별 평균 급여
-- SELECT
--     d.department_name,
--     ROUND(AVG(e.salary), 2) AS avg_salary,
--     COUNT(*) AS employee_count
-- FROM edu_hr.employees e
-- JOIN edu_hr.departments d
--     ON e.department_id = d.department_id
-- GROUP BY d.department_name
-- ORDER BY avg_salary DESC;

-- HR 3) 직원 상세 정보 조회
-- SELECT * FROM edu_hr.v_employee_detail;

-- HR 4) 관리자와 직원 셀프 조인
-- SELECT
--     e.employee_id,
--     e.last_name AS employee_name,
--     m.last_name AS manager_name
-- FROM edu_hr.employees e
-- LEFT JOIN edu_hr.employees m
--     ON e.manager_id = m.employee_id;

-- CO 1) 주문 요약 조회
-- SELECT * FROM edu_co.v_order_summary;

-- CO 2) 도시별 매출
-- SELECT
--     city,
--     ROUND(SUM(order_amount), 2) AS total_sales
-- FROM edu_co.v_order_summary
-- WHERE order_status <> 'CANCELLED'
-- GROUP BY city
-- ORDER BY total_sales DESC;

-- CO 3) 상품별 판매 수량과 매출
-- SELECT
--     p.product_name,
--     SUM(oi.quantity) AS total_quantity,
--     ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_rate)), 2) AS total_sales
-- FROM edu_co.order_items oi
-- JOIN edu_co.products p
--     ON oi.product_id = p.product_id
-- JOIN edu_co.orders o
--     ON oi.order_id = o.order_id
-- WHERE o.order_status <> 'CANCELLED'
-- GROUP BY p.product_name
-- ORDER BY total_sales DESC;

-- CO 4) 취소 주문을 제외한 고객 구매금액 순위
-- WITH valid_order_amounts AS (
--     SELECT
--         o.order_id,
--         o.customer_id,
--         SUM(
--             oi.quantity * oi.unit_price * (1 - oi.discount_rate)
--         ) AS order_amount
--     FROM edu_co.orders o
--     JOIN edu_co.order_items oi
--         ON o.order_id = oi.order_id
--     WHERE o.order_status <> 'CANCELLED'
--     GROUP BY o.order_id, o.customer_id
-- )
-- SELECT
--     c.customer_id,
--     c.customer_name,
--     COUNT(voa.order_id) AS order_count,
--     SUM(voa.order_amount) AS total_amount,
--     RANK() OVER (ORDER BY SUM(voa.order_amount) DESC) AS spending_rank
-- FROM valid_order_amounts voa
-- JOIN edu_co.customers c
--     ON voa.customer_id = c.customer_id
-- GROUP BY c.customer_id, c.customer_name
-- ORDER BY total_amount DESC, c.customer_id;

-- FINANCE 1) 종목별 평균 종가
-- SELECT
--     s.stock_name,
--     ROUND(AVG(p.close_price), 2) AS avg_close_price
-- FROM edu_finance.stock_prices p
-- JOIN edu_finance.stocks s
--     ON p.stock_code = s.stock_code
-- GROUP BY s.stock_name
-- ORDER BY avg_close_price DESC;

-- FINANCE 2) 일별 수익률
-- SELECT * FROM edu_finance.v_daily_return;

-- FINANCE 3) 이동평균 포함 주가 조회
-- SELECT * FROM edu_finance.v_stock_price_with_ma;

-- FINANCE 4) 종목별 최신일 기준 가격 순위
-- WITH latest_price AS (
--     SELECT
--         *,
--         ROW_NUMBER() OVER (
--             PARTITION BY stock_code
--             ORDER BY trade_date DESC
--         ) AS rn
--     FROM edu_finance.stock_prices
-- )
-- SELECT
--     s.stock_name,
--     lp.trade_date,
--     lp.close_price,
--     RANK() OVER (ORDER BY lp.close_price DESC) AS price_rank
-- FROM latest_price lp
-- JOIN edu_finance.stocks s
--     ON lp.stock_code = s.stock_code
-- WHERE lp.rn = 1;


