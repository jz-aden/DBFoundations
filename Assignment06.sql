--*************************************************************************--
-- Title: Assignment06
-- Author: YourNameHere
-- Desc: This file demonstrates how to use Views
-- Change Log: When,Who,What
-- 2/25/2026, Jay VanderZanden, Finished Assignmnet 06
--**************************************************************************--
Begin Try
	Use Master;
	If Exists(Select Name From SysDatabases Where Name = 'Assignment06DB_JayVanderZanden')
	 Begin 
	  Alter Database [Assignment06DB_JayVanderZanden] set Single_user With Rollback Immediate;
	  Drop Database Assignment06DB_JayVanderZanden;
	 End
	Create Database Assignment06DB_JayVanderZanden;
End Try
Begin Catch
	Print Error_Number();
End Catch
go
Use Assignment06DB_JayVanderZanden;

-- Create Tables (Module 01)-- 
Create Table Categories
([CategoryID] [int] IDENTITY(1,1) NOT NULL 
,[CategoryName] [nvarchar](100) NOT NULL
);
go

Create Table Products
([ProductID] [int] IDENTITY(1,1) NOT NULL 
,[ProductName] [nvarchar](100) NOT NULL 
,[CategoryID] [int] NULL  
,[UnitPrice] [mOney] NOT NULL
);
go

Create Table Employees -- New Table
([EmployeeID] [int] IDENTITY(1,1) NOT NULL 
,[EmployeeFirstName] [nvarchar](100) NOT NULL
,[EmployeeLastName] [nvarchar](100) NOT NULL 
,[ManagerID] [int] NULL  
);
go

Create Table Inventories
([InventoryID] [int] IDENTITY(1,1) NOT NULL
,[InventoryDate] [Date] NOT NULL
,[EmployeeID] [int] NOT NULL -- New Column
,[ProductID] [int] NOT NULL
,[Count] [int] NOT NULL
);
go

-- Add Constraints (Module 02) -- 
Begin  -- Categories
	Alter Table Categories 
	 Add Constraint pkCategories 
	  Primary Key (CategoryId);

	Alter Table Categories 
	 Add Constraint ukCategories 
	  Unique (CategoryName);
End
go 

Begin -- Products
	Alter Table Products 
	 Add Constraint pkProducts 
	  Primary Key (ProductId);

	Alter Table Products 
	 Add Constraint ukProducts 
	  Unique (ProductName);

	Alter Table Products 
	 Add Constraint fkProductsToCategories 
	  Foreign Key (CategoryId) References Categories(CategoryId);

	Alter Table Products 
	 Add Constraint ckProductUnitPriceZeroOrHigher 
	  Check (UnitPrice >= 0);
End
go

Begin -- Employees
	Alter Table Employees
	 Add Constraint pkEmployees 
	  Primary Key (EmployeeId);

	Alter Table Employees 
	 Add Constraint fkEmployeesToEmployeesManager 
	  Foreign Key (ManagerId) References Employees(EmployeeId);
End
go

Begin -- Inventories
	Alter Table Inventories 
	 Add Constraint pkInventories 
	  Primary Key (InventoryId);

	Alter Table Inventories
	 Add Constraint dfInventoryDate
	  Default GetDate() For InventoryDate;

	Alter Table Inventories
	 Add Constraint fkInventoriesToProducts
	  Foreign Key (ProductId) References Products(ProductId);

	Alter Table Inventories 
	 Add Constraint ckInventoryCountZeroOrHigher 
	  Check ([Count] >= 0);

	Alter Table Inventories
	 Add Constraint fkInventoriesToEmployees
	  Foreign Key (EmployeeId) References Employees(EmployeeId);
End 
go

-- Adding Data (Module 04) -- 
Insert Into Categories 
(CategoryName)
Select CategoryName 
 From Northwind.dbo.Categories
 Order By CategoryID;
go

Insert Into Products
(ProductName, CategoryID, UnitPrice)
Select ProductName,CategoryID, UnitPrice 
 From Northwind.dbo.Products
  Order By ProductID;
go

Insert Into Employees
(EmployeeFirstName, EmployeeLastName, ManagerID)
Select E.FirstName, E.LastName, IsNull(E.ReportsTo, E.EmployeeID) 
 From Northwind.dbo.Employees as E
  Order By E.EmployeeID;
go

Insert Into Inventories
(InventoryDate, EmployeeID, ProductID, [Count])
Select '20170101' as InventoryDate, 5 as EmployeeID, ProductID, UnitsInStock
From Northwind.dbo.Products
UNIOn
Select '20170201' as InventoryDate, 7 as EmployeeID, ProductID, UnitsInStock + 10 -- Using this is to create a made up value
From Northwind.dbo.Products
UNIOn
Select '20170301' as InventoryDate, 9 as EmployeeID, ProductID, UnitsInStock + 20 -- Using this is to create a made up value
From Northwind.dbo.Products
Order By 1, 2
go

-- Show the Current data in the Categories, Products, and Inventories Tables
Select * From Categories;
go
Select * From Products;
go
Select * From Employees;
go
Select * From Inventories;
go

/********************************* Questions and Answers *********************************/
print 
'NOTES------------------------------------------------------------------------------------ 
 1) You can use any name you like for you views, but be descriptive and consistent
 2) You can use your working code from assignment 5 for much of this assignment
 3) You must use the BASIC views for each table after they are created in Question 1
------------------------------------------------------------------------------------------'

-- Question 1 (5% pts): How can you create BACIC views to show data from each table in the database.
-- NOTES: 1) Do not use a *, list out each column!
--        2) Create one view per table!
--		  3) Use SchemaBinding to protect the views from being orphaned!

go
Create View vCategories
WITH SCHEMABINDING
As
  Select[CategoryID],[CategoryName]
  -- need to use dbo because of schemabinding
  From dbo.Categories;
Go
;
Create View vProducts
WITH SCHEMABINDING
As
	Select[ProductID],[productName],[CategoryID],[UnitPrice]
	From dbo.Products;
Go
;
Create View vEmployees
WITH SCHEMABINDING
As
	Select [EmployeeID],[EmployeeFirstName],[EmployeeLastName],[ManagerID]
	From dbo.Employees;
Go
;
Create View vInventories
WITH SCHEMABINDING
As
	Select [InventoryID], [InventoryDate], [EmployeeID], [ProductID], [Count]
	From dbo.Inventories;
;
Go



select * From vCategories
select * From vProducts
Select * From vEmployees
Select * From vInventories

-- Question 2 (5% pts): How can you set permissions, so that the public group CANNOT select data 
-- from each table, but can select data from each view?

-- blocks public group from using these tables
Deny Select on Categories to Public;
Deny Select on Products to Public;
Deny Select on Employees to Public;
Deny Select on Inventories to Public;
go

-- Allows public groupp to use the views
Grant Select on vCategories to Public;
Grant Select on vProducts to Public;
Grant Select on vEmployees to Public;
Grant Select on vInventories to Public;
go


-- Question 3 (10% pts): How can you create a view to show a list of Category and Product names, 
-- and the price of each product?
-- Order the result by the Category and Product!
Create or ALter View vProductsByCategories
As
--spoofs the views to allow the use of the order by clause
Select Top 100000
-- selected columns
	vCategories.CategoryName, vProducts.ProductName, vProducts.UnitPrice
		From vProducts
		-- Joins all the tables necessary to get the infomration I wish to Display
		Join vCategories
		On vProducts.CategoryID = vCategories.CategoryID
		Order By CategoryName, ProductName
go

--select * From vProductsByCategories


-- Question 4 (10% pts): How can you create a view to show a list of Product names 
-- and Inventory Counts on each Inventory Date?
-- Order the results by the Product, Date, and Count!



Create View vInventoriesByProductsByDates
As
Select Top 100000
	 vProducts.ProductName,  vInventories.InventoryDate, vInventories.Count
		From vProducts
	-- Joins all the tables necessary to get the infomration I wish to Display
		Join vInventories On vProducts.ProductID = vInventories.ProductID
		Order By InventoryDate, ProductName, Count
go

--select * from vInventoriesByProductsByDates

-- Question 5 (10% pts): How can you create a view to show a list of Inventory Dates 
-- and the Employee that took the count?
-- Order the results by the Date and return only one row per date!
Create View vInventoriesByEmployeesByDates
As
Select Distinct Top 100000
	vInventories.InventoryDate, vEmployees.EmployeeFirstName +' ' + vEmployees.EmployeeLastName as EmployeeName
		From vInventories
		-- Joins all the tables necessary to get the infomration I wish to Display
		Join vEmployees On vInventories.EmployeeID = vEmployees.EmployeeID
		Order By InventoryDate
go

--Select * From vInventoriesByEmployeesByDates

-- Here is are the rows selected from the view:

-- InventoryDate	EmployeeName
-- 2017-01-01	    Steven Buchanan
-- 2017-02-01	    Robert King
-- 2017-03-01	    Anne Dodsworth

-- Question 6 (10% pts): How can you create a view show a list of Categories, Products, 
-- and the Inventory Date and Count of each product?
-- Order the results by the Category, Product, Date, and Count!

Create View vInventoriesByProductsByCategories
As
Select Top 100000
	vCategories.CategoryName, vProducts.ProductName, vInventories.InventoryDate, vInventories.Count
		From vInventories
		-- Joins all the tables necessary to get the infomration I wish to Display
		Join vProducts On vProducts.ProductID = vInventories.ProductID
		Join vCategories On vCategories.CategoryID = vProducts.ProductID
		Order By CategoryName, ProductName, InventoryDate, Count
go

--select * From vInventoriesByProductsByCategories


-- Question 7 (10% pts): How can you create a view to show a list of Categories, Products, 
-- the Inventory Date and Count of each product, and the EMPLOYEE who took the count?
-- Order the results by the Inventory Date, Category, Product and Employee!
Create View vInventoriesByProductsByEmployees
As
Select Top 1000000
	vCategories.CategoryName, vProducts.ProductName, vInventories.InventoryDate, vInventories.Count, vEmployees.EmployeeFirstName +' ' + vEmployees.EmployeeLastName as EmployeeName
		From vInventories
		-- Joins all the tables necessary to get the infomration I wish to Display
		Join vEmployees on vEmployees.EmployeeID = vInventories.EmployeeID
		Join vProducts On vProducts.ProductID = vInventories.ProductID
		Join vCategories On vCategories.CategoryID = vProducts.CategoryID
		Order By InventoryDate, CategoryName, ProductName, EmployeeName
go

--Select * From vInventoriesByProductsByEmployees


-- Question 8 (10% pts): How can you create a view to show a list of Categories, Products, 
-- the Inventory Date and Count of each product, and the Employee who took the count
-- for the Products 'Chai' and 'Chang'? 

Create View vInventoriesForChaiAndChangByEmployees
As
Select Top 100000
	vCategories.CategoryName, vProducts.ProductName, vInventories.InventoryDate, vInventories.Count, vEmployees.EmployeeFirstName +' ' + vEmployees.EmployeeLastName as EmployeeName
		From vProducts
		Join vCategories on vCategories.CategoryID = vProducts.CategoryID
		Join vInventories on vProducts.ProductID = vInventories.ProductID
		Join vEmployees on vEmployees.EmployeeID = vInventories.EmployeeID
		Where vProducts.ProductID = 1 or vProducts.ProductID = 2
		Order By InventoryDate, CategoryName, ProductName
Go

--Select * From vInventoriesForChaiAndChangByEmployees


-- Question 9 (10% pts): How can you create a view to show a list of Employees and the Manager who manages them?
-- Order the results by the Manager's name!
Create View vEmployeesByManager
As
select Top 100000
	M.EmployeeFirstName + ' ' + M.EmployeeLastName As Manager, E.EmployeeFirstName + ' ' + E.EmployeeLastName As Employee
	-- A self join to display what I wish
		From vEmployees As E Join vEmployees As M
		On E.ManagerID = M.EmployeeID
		Order By Manager, Employee
Go

--Select * From vEmployeesByManager


-- Question 10 (20% pts): How can you create one view to show all the data from all four 
-- BASIC Views? Also show the Employee's Manager Name and order the data by 
-- Category, Product, InventoryID, and Employee.

Create View vInventoriesByProductsByCategoriesByEmployees
As
Select Top 100000
	M.EmployeeFirstName + ' ' + M.EmployeeLastName As Manager, E.EmployeeFirstName + ' ' + E.EmployeeLastName As Employee, vProducts.ProductID, ProductName,  
		   vCategories.CategoryID, CategoryName, vInventories.InventoryID, vInventories.InventoryDate, vInventories.Count, vProducts.UnitPrice
		From vEmployees As E Join vEmployees As M On E.ManagerID = M.EmployeeID
		Join vInventories On vInventories.EmployeeID = E.EmployeeID
		Join vProducts On vProducts.ProductID = vInventories.ProductID
		Join vCategories On vCategories.CategoryID = vProducts.CategoryID
		Order By CategoryName, ProductName, InventoryID, Employee
Go

--Select * From vInventoriesByProductsByCategoriesByEmployees


-- Test your Views (NOTE: You must change the your view names to match what I have below!)
Print 'Note: You will get an error until the views are created!'
Select * From [dbo].[vCategories]
Select * From [dbo].[vProducts]
Select * From [dbo].[vInventories]
Select * From [dbo].[vEmployees]

Select * From [dbo].[vProductsByCategories]
Select * From [dbo].[vInventoriesByProductsByDates]
Select * From [dbo].[vInventoriesByEmployeesByDates]
Select * From [dbo].[vInventoriesByProductsByCategories]
Select * From [dbo].[vInventoriesByProductsByEmployees]
Select * From [dbo].[vInventoriesForChaiAndChangByEmployees]
Select * From [dbo].[vEmployeesByManager]
Select * From [dbo].[vInventoriesByProductsByCategoriesByEmployees]

/***************************************************************************************/