Create database BikeStoreIB
Use BikeStoreIB

Create table brands ( 
   Brand_id int PRIMARY KEY identity,
   Brand_name varchar(50)
   )

 

Bulk insert brands
from 'C:\BikeStore\brands.csv'
with (
    firstrow = 2,
    fieldterminator = ',',
    rowterminator = '\n'
)


Select * from brands


Create table categories (
   Category_id int PRIMARY KEY identity,
   Category_name varchar(50)
   )

Bulk insert categories
from 'C:\BikeStore\categories.csv'
with (
    firstrow = 2,
    fieldterminator = ',',
    rowterminator = '\n'
)

Select * from categories

Create table customers (
   Customer_id int PRIMARY KEY identity,
   First_name varchar(50),
   Last_name varchar(50),
   Phone varchar(20),
   Email nvarchar(50),
   Street nvarchar(50),
   City varchar(50),
   State varchar(5),
   Zip_code int
   )

   Bulk insert customers
from 'C:\BikeStore\customers.csv'
with (
    firstrow = 2,
    fieldterminator = ',',
    rowterminator = '\n'
)

Select * from customers


Create table stores(
   store_id int PRIMARY KEY,
   store_name varchar(50),
   phone varchar(50),
   email varchar(50),
   street varchar(50),
   city varchar(50),
   state varchar(5),
   zip_code int
   )

Bulk insert stores
from '‪C:\Users\User\Downloads\BikeStore\stores.csv'
with (
    firstrow = 2,
    fieldterminator = ',',
    rowterminator = '\n'
)
 Select * from stores

Create table staffs(
   staff_id int PRIMARY KEY identity,
   first_name varchar(50),
   last_name varchar(50),
   email varchar(50),
   phone varchar(50),
   active int,
   store_id int FOREIGN KEY REFERENCES stores(store_id),
   manager_id int,
   FOREIGN KEY (manager_id) REFERENCES staffs(staff_id)
   )

   Bulk insert staffs
from 'C:\Users\User\Downloads\BikeStore\staffs.csv'
with (
    firstrow = 2,
    fieldterminator = ',',
    rowterminator = '\n'
)

Create table products(
   product_id int PRIMARY KEY identity,
   product_name varchar(50),
   brand_id int FOREIGN KEY REFERENCES brands(brand_id),
   category_id int FOREIGN KEY REFERENCES categories(category_id),
   model_year int,
   list_price decimal(15, 3)
   )

   Bulk insert products
from 'C:\Users\User\Downloads\BikeStore\products.csv'
with (
    firstrow = 2,
    fieldterminator = ',',
    rowterminator = '\n'
	)


Create table orders(
   order_id int PRIMARY KEY identity,
   customer_id int FOREIGN KEY REFERENCES customers(Customer_id),
   order_status int,
   order_date date,
   required_date date,
   shipped_date date,
   store_id int FOREIGN KEY REFERENCES stores(store_id),
   staff_id int FOREIGN KEY REFERENCES staffs(staff_id)
 )

    Bulk insert orders
from 'C:\Users\User\Downloads\BikeStore\orders.csv'
with (
    firstrow = 2,
    fieldterminator = ',',
    rowterminator = '\n'
	)


Create table order_items (
   order_id int FOREIGN KEY REFERENCES orders(order_id),
   item_id int PRIMARY KEY,
   product_id int FOREIGN KEY REFERENCES products(product_id), 
   quantity int,
   list_price decimal(10, 2),
   discount decimal(10, 2)
   )

   Bulk insert order_items
from 'C:\Users\User\Downloads\BikeStore\orders_items.csv'
with (
    firstrow = 2,
    fieldterminator = ',',
    rowterminator = '\n'
	)


Create table stocks(
   store_id int FOREIGN KEY REFERENCES stores(store_id),
   product_id int FOREIGN KEY REFERENCES products(product_id),
   quantity int
   )

   Bulk insert stocks
from '‪C:\Users\User\Downloads\BikeStore\stocks.csv'
with (
    firstrow = 2,
    fieldterminator = ',',
    rowterminator = '\n'
	)

 
------------------------------------------------------------------------------------------------------------------------------------------------------------------

 --Total Revenue


Create view vw_TotalRevenue as 
select SUM( isnull(oi.quantity, 0) * isnull(oi.list_price, 0) * isnull(1 - oi.discount, 1)) as TotalRevenue
From order_items oi

Select * from vw_TotalRevenue

--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

--Average Order Value

Create view vw_AOV as 
select SUM( isnull(oi.quantity, 0) * isnull(oi.list_price, 0) * isnull(1 - oi.discount, 1)) / count(distinct oi.order_id) as AOV
From order_items oi

---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

--Inventory Turnover

Create view vw_Inventory_turnover as 
Select 
Sum(oi.quantity * p.list_price) as COGS,
Avg(s.quantity) as avg_inventory,
Sum(oi.quantity * p.list_price)  
  /  Avg(s.quantity) as inventory_turnover
  From order_items oi
  Join products p on oi.product_id = p.product_id
  Join stocks s on p.product_id = s.product_id


  ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

  --Revenue by Store
  
  Create view vw_RevenueByStore as
  Select s.store_id,
  s.store_name,
  Sum(oi.quantity * oi.list_price * (1-oi.discount)) as revenue
  from stores
  Join orders o on s.store.id = o.store.id
  join order_items oi on o.order_id = oi.order_id
  group by s.store_id, s.store_name

  -----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

  --Gross Profit by category

  Create view vw_GrossProfitByCategory as 
  Select c.category_name,
  Sum(oi.list_price * oi.quantity)  -  Sum(p.cost_price * oi.quantity) AS gross_profit
  from categories c
  join products p on c.category_id = p.category_id
  join order_items oi on p.product_id = oi.product_id
  group by c.category_name

  ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

  --Staff Revenue Contribution

  Create Procedure sp_StaffPerformance
    @staff_id INT
as
  begin
     select
        Sum(oi.quantity * oi.list_price) AS revenue
    from orders o
    join order_items oi ON o.order_id = oi.order_id
    where o.staff_id = @staff_id;
  end

  ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------

--Sales by brand

  Create procedure sp_SalesByBrand
as
 begin
    select
        b.brand_name,  
        Sum(oi.quantity * oi.list_price) as total_sales  
    from brands b  
    join products p on b.brand_id = p.brand_id  
    join order_items oi on p.product_id = oi.product_id  
    group by b.brand_name;
end

