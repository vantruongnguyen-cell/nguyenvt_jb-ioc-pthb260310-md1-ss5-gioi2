create table customers (
	customer_id serial primary key,
	customer_name varchar(100),
	city varchar(50)
);

--Tạo dữ liệu mẫu
insert into customers (customer_name, city) values
('Nguyễn Văn A', 'Hà Nội'),
('Trần Thị B', 'Đà Nẵng'),
('Lê Văn C', 'Hồ Chí Minh'),
('Phạm Thị D', 'Hà Nội'),
('Hoàng Minh E', 'Hải Phòng'),
('Vũ Thị F', 'Cần Thơ');

create table orders(
	order_id serial primary key,
	customer_id int references customers(customer_id),
	order_date date,
	total_amount numeric(10, 2)
);
-- Tạo dữ liệu mẫu
insert into orders (customer_id, order_date, total_amount) values
(1, '2024-12-20', 3000),
(2, '2025-01-05', 1500),
(1, '2025-02-10', 2500),
(3, '2025-02-15', 4000),
(4, '2025-03-01', 800),
(5, '2025-03-10', 1200),
(6, '2025-03-12', 900),
(3, '2025-03-20', 5000),
(2, '2025-03-22', 1800),
(1, '2025-03-25', 3200);

create table order_items(
	item_id serial primary key,
	order_id int references orders(order_id),
	product_name varchar(100),
	quantity int,
	price numeric(10, 2)
);

insert into order_items (order_id, product_name, quantity, price) values
(1, 'Laptop Dell', 2, 1500),
(2, 'Điện thoại Samsung', 1, 1500),
(3, 'Chuột máy tính', 5, 500),
(4, 'IPhone 15', 4, 1000),
(5, 'Tai nghe Bluetooth', 2, 400),
(6, 'Máy in Canon', 1, 1200),
(7, 'Bàn phím cơ', 3, 300),
(8, 'MacBook Pro', 1, 5000),
(9, 'Loa Bluetooth', 2, 900),
(10, 'Laptop HP', 1, 3200);


-- 1. Hiển thị danh sách tất cả đơn hàng với các cột
select
	c.customer_name,
	o.order_date,
	o.total_amount
	from orders o
	join customers c on o.customer_id = c.customer_id;

-- 2. Tính các thông tin tổng hợp
select 
	sum(total_amount) as total_revenue,
	avg(total_amount) as avg_order,
	max(total_amount) as max_order,
	min(total_amount) as min_order,
	count(order_id) as order_count
from orders;

-- 3. Group by/having tính tổng doanh thu theo từng thành phố
select 	
	c.city,
	sum(o.total_amount) as total_revenue
	from customers c
	join orders o on c.customer_id = o.customer_id
	group by c.city
	having sum(o.total_amount) > 10000;

-- 4. Liệt kê các sản phẩm đã bán kèm tên kh, ngày đặt, số lượng và giá, join 3 bảng
select 
	c.customer_name,
	o.order_date,
	oi.quantity,
	oi.price
	from order_items oi
	join orders o on o.order_id = oi.order_id
	join customers c on o.customer_id = c.customer_id;

-- 5. Subquery: Tìm tên khách hàng có tổng doanh thu cao nhất, gợi ý dùng sum(total_amount)
select
	customer_name
	from customers
	where customer_id = (
		select customer_id
		from orders
		group by customer_id 
		having sum(total_amount) = (
			select max(t.total_rev)
			from(
				select sum(total_amount) as total_rev
				from orders
				group by customer_id
			) t
		)
	);

-- 6. Union : dùng union hiển thi danh sách tất cả thành phố có khách hàng hoặc đơn hàng 
select city from customers
	union select city from customers c
	join orders o on o.customer_id = c.customer_id;

-- 7. Dùng intersect hiển thị các thành phố vừa có đơn hàng vừa có khách hàng
select city from customers
	intersect select city from customers c
	join orders o on o.customer_id = c.customer_id;