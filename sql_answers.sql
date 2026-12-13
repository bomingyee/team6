-- SQL 학습 답안
-- 전제: .SQL 초기화 스크립트를 Supabase에서 먼저 실행합니다.
-- 각 쿼리는 하나씩 실행해 결과를 확인하세요.

-- ============================================================
-- STEP 0. 데이터 구조 확인
-- ============================================================

-- 0-1
SELECT * FROM edu_hr.employees;
SELECT employee_id, first_name, last_name, hire_date, job_id, salary, department_id
FROM edu_hr.employees;

-- 0-2
SELECT * FROM edu_co.orders;
SELECT order_id, customer_id, order_date, order_status, payment_method
FROM edu_co.orders;

-- 0-3
SELECT stock_code, trade_date, open_price, high_price, low_price, close_price, volume
FROM edu_finance.stock_prices;

-- ============================================================
-- STEP 1. SELECT / DISTINCT / ORDER BY / LIMIT
-- ============================================================

-- 1-1
SELECT employee_id, first_name, last_name, email, hire_date, department_id
FROM edu_hr.employees
ORDER BY employee_id;

-- 1-2
SELECT DISTINCT city
FROM edu_co.customers
ORDER BY city;

-- 1-3
SELECT product_id, product_name, list_price
FROM edu_co.products
ORDER BY list_price DESC
LIMIT 5;

-- 1-4
SELECT stock_name || ' (' || stock_code || ')' AS display_name
FROM edu_finance.stocks
ORDER BY stock_code;

-- ============================================================
-- STEP 2. WHERE / AND / OR / IN / BETWEEN / CASE
-- ============================================================

-- 2-1
SELECT employee_id, first_name, last_name, salary
FROM edu_hr.employees
WHERE department_id = 80
  AND salary >= 9000
ORDER BY salary DESC;

-- 2-2
SELECT order_id, customer_id, order_date, order_status, payment_method
FROM edu_co.orders
WHERE payment_method IN ('CARD', 'KAKAO_PAY')
  AND order_status <> 'CANCELLED';

-- 2-3
SELECT stock_code, trade_date, close_price
FROM edu_finance.stock_prices
WHERE stock_code = '005930'
  AND trade_date BETWEEN '2026-01-05' AND '2026-01-08'
ORDER BY trade_date;

-- 2-4
SELECT stock_code, trade_date, open_price, close_price,
       CASE
           WHEN close_price > open_price THEN '상승'
           WHEN close_price < open_price THEN '하락'
           ELSE '보합'
       END AS price_direction
FROM edu_finance.stock_prices
ORDER BY stock_code, trade_date;

-- ============================================================
-- STEP 3. 집계 함수 / GROUP BY
-- ============================================================

-- 3-1
SELECT department_id,
       COUNT(*) AS employee_count,
       ROUND(AVG(salary), 2) AS avg_salary,
       MAX(salary) AS max_salary
FROM edu_hr.employees
WHERE department_id IS NOT NULL
GROUP BY department_id
ORDER BY department_id;

-- 3-2
SELECT order_status, COUNT(*) AS order_count
FROM edu_co.orders
GROUP BY order_status
ORDER BY order_status;

-- 3-3
SELECT stock_code,
       COUNT(*) AS trading_days,
       ROUND(AVG(close_price), 2) AS avg_close_price,
       MAX(close_price) AS max_close_price,
       MIN(close_price) AS min_close_price,
       SUM(volume) AS total_volume
FROM edu_finance.stock_prices
GROUP BY stock_code
ORDER BY stock_code;

-- ============================================================
-- STEP 4. HAVING
-- ============================================================

-- 4-1
SELECT department_id, ROUND(AVG(salary), 2) AS avg_salary
FROM edu_hr.employees
WHERE department_id IS NOT NULL
GROUP BY department_id
HAVING AVG(salary) >= 10000
ORDER BY avg_salary DESC;

-- 4-2
SELECT customer_id, COUNT(*) AS order_count
FROM edu_co.orders
WHERE order_status <> 'CANCELLED'
GROUP BY customer_id
HAVING COUNT(*) >= 2;

-- 4-3
SELECT stock_code, SUM(volume) AS total_volume
FROM edu_finance.stock_prices
GROUP BY stock_code
HAVING SUM(volume) >= 50000000
ORDER BY total_volume DESC;

-- ============================================================
-- STEP 5. INNER JOIN / JOIN + GROUP BY
-- ============================================================

-- 5-1
SELECT e.employee_id, e.first_name, e.last_name, e.salary, d.department_name
FROM edu_hr.employees e
JOIN edu_hr.departments d ON e.department_id = d.department_id
ORDER BY e.employee_id;

-- 5-2
SELECT c.customer_id, c.customer_name, COUNT(o.order_id) AS order_count
FROM edu_co.customers c
JOIN edu_co.orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY order_count DESC, c.customer_id;

-- 5-3
SELECT s.stock_name, s.sector,
       ROUND(AVG(p.close_price), 2) AS avg_close_price,
       SUM(p.volume) AS total_volume
FROM edu_finance.stocks s
JOIN edu_finance.stock_prices p ON s.stock_code = p.stock_code
GROUP BY s.stock_code, s.stock_name, s.sector
ORDER BY s.stock_name;

-- ============================================================
-- STEP 6. LEFT / RIGHT / FULL JOIN
-- ============================================================

-- 6-1
SELECT s.stock_code, s.stock_name, p.trade_date, p.close_price
FROM edu_finance.stocks s
LEFT JOIN edu_finance.stock_prices p ON s.stock_code = p.stock_code
ORDER BY s.stock_code, p.trade_date;

-- 6-2
SELECT s.stock_code, s.stock_name
FROM edu_finance.stocks s
LEFT JOIN edu_finance.stock_prices p ON s.stock_code = p.stock_code
WHERE p.stock_code IS NULL;

-- 6-3
SELECT s.stock_code, s.stock_name, p.trade_date, p.close_price
FROM edu_finance.stocks s
RIGHT JOIN edu_finance.stock_prices p ON s.stock_code = p.stock_code
ORDER BY p.stock_code, p.trade_date;

-- 6-4
SELECT s.stock_code AS stock_code_from_stocks,
       s.stock_name, p.trade_date, p.close_price
FROM edu_finance.stocks s
FULL JOIN edu_finance.stock_prices p ON s.stock_code = p.stock_code
ORDER BY COALESCE(s.stock_code, p.stock_code), p.trade_date;

-- ============================================================
-- STEP 7. 단일행 서브쿼리
-- ============================================================

-- 7-1
SELECT employee_id, first_name, last_name, salary
FROM edu_hr.employees
WHERE salary > (SELECT AVG(salary) FROM edu_hr.employees)
ORDER BY salary DESC;

-- 7-2
SELECT product_id, product_name, list_price
FROM edu_co.products
WHERE list_price > (SELECT AVG(list_price) FROM edu_co.products)
ORDER BY list_price DESC;

-- 7-3
SELECT stock_code, trade_date, volume
FROM edu_finance.stock_prices
WHERE volume > (SELECT AVG(volume) FROM edu_finance.stock_prices)
ORDER BY volume DESC;

-- ============================================================
-- STEP 8. 스칼라 서브쿼리
-- ============================================================

-- 8-1
SELECT employee_id, first_name, last_name, salary,
       (SELECT AVG(salary) FROM edu_hr.employees) AS company_avg_salary,
       salary - (SELECT AVG(salary) FROM edu_hr.employees) AS salary_difference
FROM edu_hr.employees
ORDER BY employee_id;

-- 8-2
SELECT product_id, product_name, list_price,
       (SELECT AVG(list_price) FROM edu_co.products) AS avg_product_price,
       list_price - (SELECT AVG(list_price) FROM edu_co.products) AS price_difference
FROM edu_co.products
ORDER BY product_id;

-- 8-3
SELECT stock_code, trade_date, close_price,
       (SELECT AVG(close_price) FROM edu_finance.stock_prices) AS avg_close_price,
       close_price - (SELECT AVG(close_price) FROM edu_finance.stock_prices) AS price_difference
FROM edu_finance.stock_prices
ORDER BY stock_code, trade_date;

-- ============================================================
-- STEP 9. 다중행 서브쿼리
-- ============================================================

-- 9-1
SELECT employee_id, first_name, last_name, job_id, salary
FROM edu_hr.employees
WHERE job_id IN (
    SELECT job_id FROM edu_hr.jobs WHERE min_salary >= 6000
)
ORDER BY employee_id;

-- 9-2
SELECT customer_id, customer_name
FROM edu_co.customers
WHERE customer_id IN (
    SELECT customer_id FROM edu_co.orders WHERE order_status = 'SHIPPED'
);

-- 9-3
SELECT stock_code, trade_date, close_price
FROM edu_finance.stock_prices
WHERE stock_code IN (SELECT stock_code FROM edu_finance.watchlist)
ORDER BY stock_code, trade_date;

-- ============================================================
-- STEP 10. FROM 서브쿼리
-- ============================================================

-- 10-1
SELECT *
FROM (
    SELECT department_id, COUNT(*) AS employee_count, AVG(salary) AS avg_salary
    FROM edu_hr.employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
) AS department_summary
HAVING (AVG_SALARY) >=  8000
   AND employee_count >= 3
ORDER BY AVG_SALARY DESC;
-- WHERE avg_salary >= 8000
--   AND employee_count >= 3
-- ORDER BY avg_salary DESC;

-- 10-2
SELECT *
FROM (
    SELECT o.order_id,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_rate)) AS order_amount
    FROM edu_co.orders o
    JOIN edu_co.order_items oi ON o.order_id = oi.order_id
    GROUP BY o.order_id
) AS order_summary
WHERE order_amount >= 500000
ORDER BY order_amount DESC;

-- 10-3
SELECT *
FROM (
    SELECT stock_code, AVG(close_price) AS avg_close_price, SUM(volume) AS total_volume
    FROM edu_finance.stock_prices
    GROUP BY stock_code
) AS stock_summary
WHERE total_volume >= 50000000
ORDER BY total_volume DESC;

-- ============================================================
-- STEP 11. CTE 1개
-- ============================================================

-- 11-1
WITH department_summary AS (
    SELECT department_id, COUNT(*) AS employee_count,
           AVG(salary) AS avg_salary, MAX(salary) AS max_salary
    FROM edu_hr.employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
)
SELECT * FROM department_summary ORDER BY avg_salary DESC;

-- 11-2
WITH order_amounts AS (
    SELECT o.order_id, o.customer_id, o.order_date, o.order_status,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_rate)) AS order_amount
    FROM edu_co.orders o
    JOIN edu_co.order_items oi ON o.order_id = oi.order_id
    GROUP BY o.order_id, o.customer_id, o.order_date, o.order_status
)
SELECT * FROM order_amounts ORDER BY order_id;

-- 11-3
WITH stock_summary AS (
    SELECT stock_code, AVG(close_price) AS avg_close_price, SUM(volume) AS total_volume
    FROM edu_finance.stock_prices
    GROUP BY stock_code
)
SELECT s.stock_name, s.sector, ss.avg_close_price, ss.total_volume
FROM stock_summary ss
JOIN edu_finance.stocks s ON s.stock_code = ss.stock_code
ORDER BY ss.avg_close_price DESC;

-- ============================================================
-- STEP 12. CTE 2개
-- ============================================================

-- 12-1
WITH filtered_employees AS (
    SELECT department_id, salary
    FROM edu_hr.employees
    WHERE department_id IS NOT NULL AND salary >= 5000
), department_summary AS (
    SELECT department_id, COUNT(*) AS employee_count,
           AVG(salary) AS avg_salary
    FROM filtered_employees
    GROUP BY department_id
)
SELECT * FROM department_summary ORDER BY department_id;

-- 12-2
WITH order_amounts AS (
    SELECT o.order_id, o.customer_id,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_rate)) AS order_amount
    FROM edu_co.orders o
    JOIN edu_co.order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status <> 'CANCELLED'
    GROUP BY o.order_id, o.customer_id
), customer_summary AS (
    SELECT customer_id, COUNT(*) AS order_count, SUM(order_amount) AS total_amount
    FROM order_amounts
    GROUP BY customer_id
)
SELECT cs.*, c.customer_name
FROM customer_summary cs
JOIN edu_co.customers c ON c.customer_id = cs.customer_id
WHERE total_amount >= 500000
ORDER BY total_amount DESC;

-- 12-3
WITH daily_change AS (
    SELECT stock_code, trade_date, close_price - open_price AS price_change, volume
    FROM edu_finance.stock_prices
), stock_summary AS (
    SELECT stock_code, AVG(price_change) AS avg_change,
           COUNT(*) FILTER (WHERE price_change > 0) AS rising_days,
           SUM(volume) AS total_volume
    FROM daily_change
    GROUP BY stock_code
)
SELECT * FROM stock_summary WHERE rising_days >= 5 ORDER BY avg_change DESC;

-- ============================================================
-- STEP 13. 집합연산
-- ============================================================

-- 13-1 UNION
SELECT stock_code FROM edu_finance.stock_prices GROUP BY stock_code HAVING SUM(volume) >= 50000000
UNION
SELECT stock_code FROM edu_finance.watchlist;

-- 13-2 UNION ALL
SELECT stock_code FROM edu_finance.stock_prices GROUP BY stock_code HAVING SUM(volume) >= 50000000
UNION ALL
SELECT stock_code FROM edu_finance.watchlist;

-- 13-3 INTERSECT
SELECT stock_code FROM edu_finance.stock_prices GROUP BY stock_code HAVING SUM(volume) >= 50000000
INTERSECT
SELECT stock_code FROM edu_finance.watchlist;

-- 13-4 EXCEPT
SELECT stock_code FROM edu_finance.stock_prices GROUP BY stock_code HAVING SUM(volume) >= 50000000
EXCEPT
SELECT stock_code FROM edu_finance.watchlist;

-- ============================================================
-- STEP 14. Window Function
-- ============================================================

-- 14-1
SELECT stock_code, trade_date, close_price,
       LAG(close_price) OVER (PARTITION BY stock_code ORDER BY trade_date) AS prev_close_price
FROM edu_finance.stock_prices
ORDER BY stock_code, trade_date;

-- 14-2
WITH numbered AS (
    SELECT p.*, ROW_NUMBER() OVER (
        PARTITION BY stock_code ORDER BY trade_date DESC
    ) AS row_number
    FROM edu_finance.stock_prices p
)
SELECT * FROM numbered WHERE row_number = 1;

-- 14-3
WITH latest AS (
    SELECT p.*, ROW_NUMBER() OVER (
        PARTITION BY stock_code ORDER BY trade_date DESC
    ) AS row_number
    FROM edu_finance.stock_prices p
)
SELECT stock_code, trade_date, close_price,
       RANK() OVER (ORDER BY close_price DESC) AS price_rank
FROM latest
WHERE row_number = 1
ORDER BY price_rank;

-- 14-4
SELECT stock_code, trade_date, volume,
       SUM(volume) OVER (
           PARTITION BY stock_code ORDER BY trade_date
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS cumulative_volume
FROM edu_finance.stock_prices
ORDER BY stock_code, trade_date;

-- 14-5
SELECT stock_code, trade_date, close_price,
       ROUND(AVG(close_price) OVER (
           PARTITION BY stock_code ORDER BY trade_date
           ROWS BETWEEN 4 PRECEDING AND CURRENT ROW
       ), 2) AS moving_avg_5
FROM edu_finance.stock_prices
ORDER BY stock_code, trade_date;

-- ============================================================
-- STEP 15. CTE + 서브쿼리 결합
-- ============================================================

-- 15-1
WITH department_summary AS (
    SELECT department_id, AVG(salary) AS avg_salary
    FROM edu_hr.employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
)
SELECT d.department_name, ds.avg_salary
FROM department_summary ds
JOIN edu_hr.departments d ON d.department_id = ds.department_id
WHERE ds.avg_salary > (SELECT AVG(salary) FROM edu_hr.employees)
ORDER BY ds.avg_salary DESC;

-- 15-2
WITH order_amounts AS (
    SELECT o.order_id, o.customer_id,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_rate)) AS order_amount
    FROM edu_co.orders o
    JOIN edu_co.order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status <> 'CANCELLED'
    GROUP BY o.order_id, o.customer_id
), customer_summary AS (
    SELECT customer_id, SUM(order_amount) AS total_amount
    FROM order_amounts
    GROUP BY customer_id
)
SELECT c.customer_id, c.customer_name, cs.total_amount
FROM customer_summary cs
JOIN edu_co.customers c ON c.customer_id = cs.customer_id
WHERE cs.total_amount > (SELECT AVG(total_amount) FROM customer_summary)
ORDER BY cs.total_amount DESC;

-- 15-3
WITH stock_summary AS (
    SELECT stock_code, AVG(close_price) AS avg_close_price, SUM(volume) AS total_volume
    FROM edu_finance.stock_prices
    GROUP BY stock_code
)
SELECT s.stock_name, s.sector, ss.avg_close_price, ss.total_volume
FROM stock_summary ss
JOIN edu_finance.stocks s ON s.stock_code = ss.stock_code
WHERE ss.stock_code IN (SELECT stock_code FROM edu_finance.watchlist)
  AND ss.avg_close_price > (SELECT AVG(close_price) FROM edu_finance.stock_prices)
ORDER BY ss.avg_close_price DESC;

-- ============================================================
-- STEP 16. 최종 통합 업무
-- ============================================================

-- 16-1 인사팀 최종 보고서
WITH department_summary AS (
    SELECT department_id, COUNT(*) AS employee_count,
           AVG(salary) AS avg_salary, MAX(salary) AS max_salary
    FROM edu_hr.employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
), ranked_departments AS (
    SELECT *, RANK() OVER (ORDER BY avg_salary DESC) AS salary_rank
    FROM department_summary
)
SELECT d.department_name, rd.employee_count,
       ROUND(rd.avg_salary, 2) AS avg_salary,
       rd.max_salary,
       ROUND((SELECT AVG(salary) FROM edu_hr.employees), 2) AS company_avg_salary,
       rd.salary_rank
FROM ranked_departments rd
JOIN edu_hr.departments d ON d.department_id = rd.department_id
WHERE rd.avg_salary > (SELECT AVG(salary) FROM edu_hr.employees)
ORDER BY rd.salary_rank, d.department_id;

-- 16-2 영업팀 최종 고객 실적
WITH order_amounts AS (
    SELECT o.order_id, o.customer_id,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_rate)) AS order_amount
    FROM edu_co.orders o
    JOIN edu_co.order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status <> 'CANCELLED'
    GROUP BY o.order_id, o.customer_id
), customer_summary AS (
    SELECT customer_id, COUNT(*) AS order_count, SUM(order_amount) AS total_amount
    FROM order_amounts
    GROUP BY customer_id
), ranked_customers AS (
    SELECT *, RANK() OVER (ORDER BY total_amount DESC) AS spending_rank
    FROM customer_summary
)
SELECT c.customer_id, c.customer_name, c.city,
       rc.order_count, rc.total_amount, rc.spending_rank
FROM ranked_customers rc
JOIN edu_co.customers c ON c.customer_id = rc.customer_id
WHERE rc.total_amount > (SELECT AVG(total_amount) FROM customer_summary)
ORDER BY rc.spending_rank, c.customer_id;

-- 16-3 투자팀 최종 관심종목 대시보드
WITH price_metrics AS (
    SELECT p.stock_code, p.trade_date, p.close_price, p.open_price, p.volume,
           LAG(p.close_price) OVER (
               PARTITION BY p.stock_code ORDER BY p.trade_date
           ) AS prev_close_price,
           AVG(p.close_price) OVER (
               PARTITION BY p.stock_code ORDER BY p.trade_date
               ROWS BETWEEN 4 PRECEDING AND CURRENT ROW
           ) AS ma_5,
           SUM(p.volume) OVER (
               PARTITION BY p.stock_code ORDER BY p.trade_date
               ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
           ) AS cumulative_volume
    FROM edu_finance.stock_prices p
), latest_metrics AS (
    SELECT pm.*,
           ROW_NUMBER() OVER (
               PARTITION BY pm.stock_code ORDER BY pm.trade_date DESC
           ) AS row_number
    FROM price_metrics pm
), dashboard AS (
    SELECT lm.*, s.stock_name, s.sector, w.memo,
           CASE
               WHEN lm.close_price > lm.open_price THEN '상승'
               WHEN lm.close_price < lm.open_price THEN '하락'
               ELSE '보합'
           END AS price_direction,
           RANK() OVER (
               ORDER BY (lm.close_price - lm.prev_close_price)
                        / NULLIF(lm.prev_close_price, 0) DESC NULLS LAST
           ) AS return_rank
    FROM latest_metrics lm
    JOIN edu_finance.stocks s ON s.stock_code = lm.stock_code
    JOIN edu_finance.watchlist w ON w.stock_code = lm.stock_code
    WHERE lm.row_number = 1
)
SELECT stock_code, stock_name, sector, memo, trade_date,
       close_price, prev_close_price,
       ROUND((close_price - prev_close_price)
             / NULLIF(prev_close_price, 0), 6) AS return_rate,
       ROUND(ma_5, 2) AS ma_5,
       cumulative_volume, price_direction, return_rank
FROM dashboard
WHERE close_price > (SELECT AVG(close_price) FROM edu_finance.stock_prices)
ORDER BY return_rank, stock_code;

-- 16-4 집합연산 최종 확인
SELECT stock_code, 'HIGH_VOLUME' AS source
FROM edu_finance.stock_prices
GROUP BY stock_code
HAVING SUM(volume) >= 50000000
UNION ALL
SELECT stock_code, 'WATCHLIST' AS source
FROM edu_finance.watchlist
ORDER BY stock_code, source;
