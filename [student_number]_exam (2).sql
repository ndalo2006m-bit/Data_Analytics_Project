----A1
CREATE DATABASE SunVolt;
GO

USE SunVolt;
GO


----A2
create table customers (
customer_id int,
marital_status varchar(50),
gender varchar(50),
annual_income int,
household_dependents int,
education_level varchar(50),
occupation varchar(50),
homeowner_status int,
vehicles_owned int,
distance_band nvarchar(50),
region varchar(50),
age int,
purchased_solar_system bit,
purchase_flag bit,
age_group nvarchar(50),
income_band nvarchar(50)
);
go
select* from customers;


USE SunVolt;
GO

SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'customers'
ORDER BY ORDINAL_POSITION;


----A3
create table distance_bands (
distance_band nvarchar(50) primary key,
installer_distance_order int not null
);
insert into distance_bands values
('0-1 km', 1),
('1-2 km', 2),
('2-5 km', 3),
('5-10 km', 4),
('10+ km', 5);
go
SELECT*
FROM distance_bands
ORDER by installer_distance_order;


USE SunVolt;
GO

SELECT
    distance_band,
    installer_distance_order
FROM dbo.distance_bands
ORDER BY installer_distance_order;


----A4   
SELECT TOP (1026) [Customer_ID]
      ,[Marital_Status]
      ,[Gender]
      ,[Annual_Income]
      ,[Household_Dependents]
      ,[Education_Level]
      ,[Occupation]
      ,[Homeowner_Status]
      ,[Vehicles_Owned]
      ,[Distance_from_Nearest_Installer]
      ,[Region]
      ,[Age]
      ,[Purchased_Solar_System]
      ,[Purchase_Flag]
      ,[Age_Group]
      ,[Income_Band]
      ,[Installer_Distance_Order]
  FROM [SunVolt].[dbo].[SunVolt_Solar_Customer_Data];

select count(*) as row_count
from SunVolt.dbo.SunVolt_Solar_Customer_Data;

SELECT COUNT(*) AS customers_row_count
FROM SunVolt.dbo.customers;

-- A4: Verify the final customers table
SELECT COUNT(*) AS customers_row_count
FROM SunVolt.dbo.customers;

-- A4: Verify the required destination columns
SELECT COLUMN_NAME
FROM SunVolt.INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'customers'
ORDER BY ORDINAL_POSITION;

-- A4: Verify distance values match the source
SELECT DISTINCT Distance_from_Nearest_Installer
FROM SunVolt.dbo.SunVolt_Solar_Customer_Data
EXCEPT
SELECT DISTINCT distance_band
FROM SunVolt.dbo.customers;
  

  ----A5
  --Delete removes all the selected rows from a table,
  --while Truncate deletes rows but will keep the table structure and Drop deletes everything, table, structure and data.
  
  
  ----B1
SELECT
    Customer_ID,
    Age,
    Annual_Income AS Income
FROM SunVolt.dbo.customers
WHERE Age >= 40
  AND Region = 'Europe';

  ----B2
SELECT DISTINCT Occupation
FROM SunVolt.dbo.customers
ORDER BY Occupation ASC;

  ----B3  
SELECT
    Customer_ID AS customer_id,
    Annual_Income AS annual_income
FROM SunVolt.dbo.customers
WHERE TRY_CONVERT(INT, REPLACE(Annual_Income, ' ', '')) BETWEEN 30000 AND 70000
ORDER BY TRY_CONVERT(INT, REPLACE(Annual_Income, ' ', '')) DESC;

----B4
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM SunVolt.dbo.customers;

  ----B5
  select Customer_ID,
         Education_Level,
         Homeowner_Status
  from SunVolt.dbo.customers
  where Education_Level in ('Bachelors', 'Graduate Degree') and Homeowner_Status = 1;

  ----B6
  select Customer_ID,
         Occupation
  from SunVolt.dbo.customers
  where Occupation like 'Man%';

  ----B7
SELECT
    Customer_ID,
    Marital_Status,
    Vehicles_Owned,
    Household_Dependents
FROM SunVolt.dbo.customers
WHERE Marital_Status = 'Single'
  AND (Vehicles_Owned >= 2 OR Household_Dependents >= 3);

 ----C1
select count(*) as customers,
        sum(case when Purchase_Flag = 1 then 1 else 0 end) as purchases,
        cast(
             sum(case when Purchase_Flag = 1 then 1 else 0 end) *100.0/ count(*) as decimal(5,2)
             ) as conversion_pct
from  SunVolt.dbo.customers;
            
----C2
select 
      Region,
      count(*) as customers,
      sum(case when Purchase_Flag = 1 then 1 else 0 end) as Purchases,
cast(
      sum(case when Purchase_Flag = 1 then 1 else 0 end) * 100.00 / count(*) as decimal(5,2)
) as conversion_pct
from SunVolt.dbo.customers
group by Region
order by conversion_pct DESC;

----C3
select
      Education_Level,
      count(*) as customers,
      round(avg(try_convert(float, replace(Annual_Income, ' ', ''))),0) as avg_income
from SunVolt.dbo.customers
group by Education_Level
having count(*) >= 100
order by avg_income desc;

----C4
select
      Age_Group,
      count(*) as customers,
      sum(case when Purchase_Flag = 1 then 1 else 0 end) as purchases
from SunVolt.dbo.customers
group by Age_Group
having sum(case when Purchase_Flag = 1 then 1 else 0 end) > 50
order by purchases desc;

----C5
select
      Gender,
      min(Age) as youngest,
      max(Age) as oldest,
      round(avg(try_convert(float,replace(annual_income, ' ', ''))),0) as avg_income
from SunVolt.dbo.customers
group by Gender;

----D1
SELECT
    distance_bands.installer_distance_order,
    COUNT(*) AS customers,
    SUM(CASE WHEN customers.purchase_flag = 1
        THEN 1 ELSE 0 END) AS purchases
FROM SunVolt.dbo.customers
INNER JOIN SunVolt.dbo.distance_bands
    ON customers.distance_band = distance_bands.distance_band
GROUP BY distance_bands.installer_distance_order
ORDER BY distance_bands.installer_distance_order ASC;

----D2
SELECT
    customer_id AS customer_id,
    annual_income AS annual_income
FROM SunVolt.dbo.customers
WHERE TRY_CONVERT(DECIMAL(18,2),
    REPLACE(annual_income, ' ', '')) >
(
    SELECT AVG(TRY_CONVERT(DECIMAL(18,2),
        REPLACE(annual_income, ' ', '')))
    FROM SunVolt.dbo.customers
);

-- D2
-- Number of rows returned: 533

----D3
SELECT
    customer_id AS customer_id,
    region AS region,
    purchase_flag AS purchase_flag
FROM SunVolt.dbo.customers
WHERE region IN
(
    SELECT region
    FROM SunVolt.dbo.customers
    GROUP BY region
    HAVING AVG(CAST(purchase_flag AS FLOAT)) > 0.45
);

----D4
SELECT
    distance_bands.distance_band,
    COUNT(customers.customer_id) AS customers
FROM SunVolt.dbo.distance_bands
LEFT JOIN SunVolt.dbo.customers
    ON distance_bands.distance_band = customers.distance_band
GROUP BY
    distance_bands.distance_band,
    distance_bands.installer_distance_order
ORDER BY distance_bands.installer_distance_order ASC;

----E1
select
      case
          when Age < 40 then 'Under 40'
          when Age between 40 and 59 then '40-59'
          else '60+'
          end as age_segment,
    count(*) as customers,
    sum(case when Purchase_Flag = 1 then 1 else 0 end) as purchases,
    cast(
         sum(case when Purchase_Flag = 1 then 1 else 0 end) * 100.00 / count (*)
         as decimal(5,2)
) as conversion_pct
from SunVolt.dbo.customers
group by
        case 
             when Age < 40 then 'Under 40'
             when Age between 40 and 59 then '40-59'
             else '60+'
             end
order by age_segment asc;

----E2
select
      Customer_ID as customer_id,
      count(*) as copies
from SunVolt.dbo.customers
group by Customer_ID
having count(*) > 1
order by Customer_ID asc;

----E3
select
      count(*) as mismatches 
from SunVolt.dbo.customers
where Purchased_Solar_System <> Purchase_Flag;

----E4
select
      count(distinct Customer_ID) as unique_buyers
from SunVolt.dbo.customers
where Purchased_Solar_System = 1;



