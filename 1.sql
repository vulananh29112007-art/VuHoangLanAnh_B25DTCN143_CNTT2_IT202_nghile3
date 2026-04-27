create database mini_mart;
use mini_mart;

create table customers(
customer_id int auto_increment primary key,
full_name varchar(100) not null,
phone varchar(15) unique not null,
address varchar(100),
customer_type varchar(20) check(customer_type in ('Normal','VIP'))
);

create table products(
product_id int auto_increment primary key,
product_name varchar(100) not null,
category varchar(50) not null,
price decimal(10,2) not null,
stock int not null
);

create table orders(
order_id int auto_increment primary key,
customer_id int not null,
order_date date,
status varchar(20) check(status in ('completed','cancelled')),
foreign key(customer_id) references customers(customer_id)
);

create table order_details(
id int auto_increment primary key,
order_id int not null,
product_id int not null,
quantity int not null,
total_price decimal(10,2),
foreign key(order_id) references orders(order_id),
foreign key(product_id) references products(product_id)
);

-- customers
insert into customers(full_name,phone,address,customer_type)
values
('nguyen van an','0901111111','ha noi','VIP'),
('tran thi mai','0902222222','hai phong','Normal'),
('le quang huy','0903333333','da nang','VIP'),
('pham lan','0904444444','ha noi','Normal'),
('do minh tuan','0905555555','hcm','Normal'),
('vu ngoc ha','0906666666','can tho','Normal'),
('hoang linh','0907777777','nam dinh','Normal');

-- products
insert into products(product_name,category,price,stock)
values
('gao st25','food',25000,100),
('sua tuoi','food',35000,80),
('mi tom','food',5000,200),
('dau goi','cosmetic',90000,50),
('sua rua mat','cosmetic',120000,30),
('son moi','cosmetic',180000,20),
('banh quy','snack',15000,60),
('keo deo','snack',10000,40),
('nuoc ngot','snack',12000,0),
('ca phe','food',70000,25);

-- orders
insert into orders(customer_id,order_date,status)
values
(1,'2025-04-01','completed'),
(2,'2025-04-02','completed'),
(3,'2025-04-03','cancelled'),
(1,'2025-04-04','completed'),
(4,'2025-04-05','completed');

-- order details
insert into order_details(order_id,product_id,quantity,total_price)
values
(1,1,2,50000),
(1,4,1,90000),
(2,2,3,105000),
(2,7,2,30000),
(2,8,5,50000),
(3,5,1,120000),
(3,6,1,180000),
(4,1,4,100000),
(4,10,1,70000),
(5,3,10,50000),
(5,4,1,90000),
(5,2,2,70000);

-- trừ kho sản phẩm id =1 đi 5
update products
set stock = stock - 5
where product_id = 1;



-- truy vấn
-- 1. sản phẩm danh mục nước giải khát giá 10k-50k còn hàng
select *
from products
where category = 'Nước giải khát'
and price between 10000 and 50000
and stock > 0;


-- 2. khách họ nguyễn hoặc ở hà nội
select *
from customers
where full_name like 'Nguyễn%'
or address = 'Hà Nội';


-- 3. tổng quan đơn hàng
select o.order_id, o.order_date, o.status, c.full_name
from orders o
join customers c
on o.customer_id = c.customer_id
order by o.order_date desc;


-- 4. in biên lai hóa đơn
select c.full_name,
o.order_date,
p.product_name,
od.quantity,
p.price
from customers c
join orders o
on c.customer_id = o.customer_id
join order_details od
on o.order_id = od.order_id
join products p
on od.product_id = p.product_id;


-- 5. khách chưa từng mua hàng
select *
from customers
where customer_id not in (
select customer_id
from orders
);



-- truy vấn nâng cao
-- 1. tổng doanh thu chỉ tính completed
select sum(od.total_price) as total_revenue
from orders o
join order_details od
on o.order_id = od.order_id
where o.status = 'completed';


-- 2. thống kê từng danh mục
select category,
count(*) as total_products,
avg(price) as avg_price
from products
group by category;


-- 3. khách chi trên 500000
select c.full_name,
sum(od.total_price) as total_spent
from customers c
join orders o
on c.customer_id = o.customer_id
join order_details od
on o.order_id = od.order_id
where o.status = 'completed'
group by c.customer_id, c.full_name
having sum(od.total_price) > 500000;


-- 4. sản phẩm có giá lớn hơn giá trung bình toàn siêu thị
select *
from products
where price >
(
select avg(price)
from products
);