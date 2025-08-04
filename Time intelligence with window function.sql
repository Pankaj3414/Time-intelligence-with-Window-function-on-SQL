create database Timeintelligence;
CREATE TABLE products (
  product_id INT PRIMARY KEY,
  product_name VARCHAR(50),
  category VARCHAR(50)
);

CREATE TABLE sales (
  sale_id INT PRIMARY KEY,
  product_id INT,
  sale_date DATE,
  quantity INT,
  amount DECIMAL(10,2),
  FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO products VALUES 
(1, 'Laptop A', 'Electronics'),
(2, 'Phone B', 'Electronics'),
(3, 'Tablet C', 'Electronics'),
(4, 'Chair D', 'Furniture'),
(5, 'Desk E', 'Furniture');

INSERT INTO sales VALUES
(101, 1, '2024-12-15', 2, 1200.00),
(102, 2, '2025-01-05', 1, 700.00),
(103, 3, '2025-01-10', 3, 1500.00),
(104, 1, '2025-02-14', 1, 600.00),
(105, 2, '2025-02-25', 2, 1400.00),
(106, 3, '2025-03-01', 1, 500.00),
(107, 4, '2025-03-15', 2, 800.00),
(108, 5, '2025-03-20', 1, 900.00),
(109, 1, '2025-04-05', 1, 600.00),
(110, 2, '2025-04-15', 1, 700.00),
(111, 3, '2025-05-10', 2, 1000.00),
(112, 4, '2025-05-15', 1, 400.00),
(113, 5, '2025-06-01', 3, 2700.00),
(114, 2, '2025-06-10', 1, 700.00),
(115, 1, '2025-06-18', 2, 1200.00);


select date_format(sale_date, "%Y - %M") as Month,
sum(amount) as total_sales
from sales
group by month
order by month;


select quarter(sale_date) as quarter, sum(amount) as total_sales
from sales
where year(sale_date) = 2025
group by quarter;


select p.category, date_format(s.sale_date, "%Y- %M") AS Month,
sum(s.amount) as total_sales
from sales s
join products p on s.product_id = p.product_id
group by p.category, month
order by month;



select Product_id, amount from sales where 
sale_date >= date_format(curdate(),"%Y-%M-01");

select * from sales
where quarter(sale_date) = quarter(curdate())
and year(sale_date) = year(curdate());


select * from sales
where year(sale_date) = year(curdate());

select
sale_date,
sum(amount) over (order by sale_date) as running_total
from sales;

select * from sales
where sale_date >= date_sub(curdate(), interval 3 month);


'Month Rolling Sales per Product';
SELECT 
  s.product_id,
  p.product_name,
  s.sale_date,
  SUM(s.amount) OVER (
    PARTITION BY s.product_id 
    ORDER BY s.sale_date 
    ROWS BETWEEN 364 PRECEDING AND CURRENT ROW
  ) AS rolling_12_month_sales
FROM sales s
JOIN products p ON s.product_id = p.product_id;


"Month-over-Month Growth";

WITH monthly_sales AS (
  SELECT 
    DATE_FORMAT(sale_date, '%Y-%m') AS month,
    SUM(amount) AS total
  FROM sales
  GROUP BY month
)
SELECT 
  month,
  total,
  LAG(total) OVER (ORDER BY month) AS prev_month,
  total - LAG(total) OVER (ORDER BY month) AS growth
FROM monthly_sales;