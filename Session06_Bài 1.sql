create database Session06;
use Session06;

-- Bai1
create table customers(
	customer_id int primary key auto_increment,
    full_name varchar(255) not null,
    city varchar(255) not null
);

create table orders(
	order_id int primary key auto_increment,
    customer_id int,
    order_date Date default(current_date()),
    status enum('pending','completed','cancelled') not null,
    foreign key (customer_id) references customers(customer_id)
);

insert into customers(full_name,city) value
('Nguyễn Thành Nam','Hà Nội'),
('Phạm Thành Đạt','Nam Định'),
('Vũ Văn Đoàn','Hưng Yên'),
('Đỗ Thị Yến','Hà Nội'),
('Cấn Thị Hoài Ngọc','Hà Nội');

select * from customers;

insert into orders(customer_id,order_date,status) value
(1,'2025-12-30','pending'),
(2,'2025-12-31','pending'),
(3,'2026-1-1','pending'),
(4,'2026-1-4','pending'),
(5,'2026-1-5','pending');

select * from orders;

select o.order_id,o.order_date,o.status,c.full_name
from orders o
join customers c
on o.customer_id = c.customer_id;

select c.customer_id,c.full_name,count(o.order_id) as total_orders
from customers c
left join orders o
on c.customer_id = o.customer_id
group by c.customer_id;

select c.customer_id,c.full_name,count(o.order_id) as total_orders
from customers c
join orders o on c.customer_id = o.customer_id
group by c.customer_id
having count(o.order_id) >= 1;


-- Bai2
ALTER TABLE orders
ADD COLUMN total_amount DECIMAL(10,2);

UPDATE orders SET total_amount = 1500000 WHERE order_id = 1;
UPDATE orders SET total_amount = 2500000 WHERE order_id = 2;
UPDATE orders SET total_amount = 1800000 WHERE order_id = 3;
UPDATE orders SET total_amount = 3200000 WHERE order_id = 4;
UPDATE orders SET total_amount = 2100000 WHERE order_id = 5;

SELECT * FROM orders;

SELECT c.customer_id,c.full_name,SUM(o.total_amount) AS total_spent
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name;

SELECT c.customer_id,c.full_name,MAX(o.total_amount) AS max_order_value
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name;

SELECT c.customer_id,c.full_name,SUM(o.total_amount) AS total_spent
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name
ORDER BY total_spent DESC;

-- Bai3
INSERT INTO orders (customer_id, order_date, status, total_amount) VALUES
(1, '2026-01-10', 'completed', 3500000),
(2, '2026-01-10', 'completed', 2800000),
(3, '2026-01-11', 'completed', 4200000),
(1, '2026-01-11', 'completed', 1500000),
(4, '2026-01-12', 'completed', 6000000);
INSERT INTO orders (customer_id, order_date, status, total_amount) VALUES
(4,'2026-01-11','completed',5000000);
SELECT order_date,SUM(total_amount) AS total_revenue
FROM orders
WHERE status = 'completed'
GROUP BY order_date;

SELECT order_date,COUNT(order_id) AS total_orders
FROM orders
GROUP BY order_date;

SELECT order_date,SUM(total_amount) AS total_revenue
FROM orders
WHERE status = 'completed'
GROUP BY order_date
HAVING SUM(total_amount) > 10000000;

-- Bai4
CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(255) NOT NULL,
    price DECIMAL(10,2) NOT NULL
);

CREATE TABLE order_items (
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO products (product_name, price) VALUES
('Laptop Dell', 15000000),
('Chuột Logitech', 500000),
('Bàn phím cơ', 1200000),
('Màn hình Samsung', 4500000),
('Tai nghe Sony', 2500000);

INSERT INTO order_items (order_id, product_id, quantity) VALUES
(6, 1, 1),
(6, 2, 2),
(7, 3, 3),
(7, 5, 2),
(8, 1, 1),
(8, 4, 1),
(9, 1, 1);

SELECT p.product_id,p.product_name,SUM(oi.quantity) AS total_quantity_sold
FROM products p
JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name;

SELECT p.product_id,p.product_name,SUM(oi.quantity * p.price) AS revenue
FROM products p
JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name;

SELECT p.product_id,p.product_name,SUM(oi.quantity * p.price) AS revenue
FROM products p
JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name
HAVING SUM(oi.quantity * p.price) > 5000000;

-- Bai5
SELECT c.customer_id,c.full_name,
COUNT(o.order_id) AS total_orders,
SUM(oi.quantity * p.price) AS total_spent,
SUM(oi.quantity * p.price) / COUNT(DISTINCT o.order_id) AS avg_order_value
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.status = 'completed'
GROUP BY c.customer_id, c.full_name
HAVING COUNT(o.order_id) >= 3 AND SUM(oi.quantity * p.price) > 10000000
ORDER BY total_spent DESC;

-- Bai6
SELECT p.product_name,
SUM(oi.quantity) AS total_quantity_sold,
SUM(oi.quantity * p.price) AS total_revenue,
SUM(oi.quantity * p.price) / SUM(oi.quantity) AS avg_selling_price
FROM products p
JOIN order_items oi ON p.product_id = oi.product_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.status = 'completed'
GROUP BY p.product_id, p.product_name
HAVING SUM(oi.quantity) >= 10
ORDER BY total_revenue DESC
LIMIT 5;
