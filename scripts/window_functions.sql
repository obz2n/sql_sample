--comparando groupby e window function
--descobrindo o total de vendas por cliente por meio do group by
SELECT
    SalesOrderID
    ,ProductID
    ,FORMAT(ModifiedDate, 'dd/MM/yyyy') AS OrderDate
    ,SUM(OrderQty) AS TotalOrderQty
FROM SALES.SalesOrderDetail
GROUP BY SalesOrderID, ProductID, ModifiedDate;

-- Descobrindo o total de vendas em todos os pedidos
SELECT
    FORMAT(ModifiedDate, 'dd/MM/yyyy') AS OrderDate
    ,SalesOrderID
    ,ProductID
    ,SUM(OrderQty) OVER (PARTITION BY ProductID) AS TotalOrderQty
FROM Sales.SalesOrderDetail
ORDER BY ProductID ASC;

-- Descobrindo o total de vendas por quantidade de produtos em todos os pedidos
SELECT
    FORMAT(ModifiedDate, 'dd/MM/yyyy') AS OrderDate
    ,SalesOrderID
    ,ProductID
    ,OrderQty
    ,SUM(OrderQty) OVER () AS  TotalOrderQty
    ,SUM(OrderQty) OVER (PARTITION BY ProductID) AS TotalOrderbyProductID
FROM Sales.SalesOrderDetail
ORDER BY ProductID ASC;

-- Descobrindo o total de vendas por quantidade de produtos e territorio em todos os pedidos
SELECT
    FORMAT(OD.ModifiedDate, 'dd/MM/yyyy') AS OrderDate
    ,OH.TerritoryID
    ,OD.SalesOrderID
    ,OD.ProductID
    ,OD.OrderQty
    ,SUM(OD.OrderQty) OVER () AS  TotalOrderQty
    ,SUM(OD.OrderQty) OVER (PARTITION BY ProductID, TerritoryID) AS TotalOrderbyProductID_TerritoryID
FROM Sales.SalesOrderDetail OD
    INNER JOIN SALES.SalesOrderHeader OH ON OD.SalesOrderID = OH.SalesOrderID
ORDER BY TerritoryID ASC;

--comparação com o group by
SELECT
    FORMAT(OD.ModifiedDate, 'dd/MM/yyyy') AS OrderDate
    ,OH.TerritoryID
    ,OD.SalesOrderID
    ,OD.ProductID
    ,OD.OrderQty
    --,SUM(OD.OrderQty) OVER() AS  TotalOrderQty
    --,SUM(OD.OrderQty) OVER (PARTITION BY ProductID, TerritoryID) AS TotalOrderbyProductID_TerritoryID
FROM Sales.SalesOrderDetail OD
    INNER JOIN SALES.SalesOrderHeader OH ON OD.SalesOrderID = OH.SalesOrderID
GROUP BY OH.TerritoryID, OD.SalesOrderID, OD.ProductID, OD.OrderQty, OD.ModifiedDate
ORDER BY TerritoryID ASC;

--utilizando rank() para classificar o maior numero de vendas ordenadas por quantidade de vendas
SELECT
    FORMAT(ModifiedDate, 'dd/MM/yyyy') AS Orderdate
    ,SalesOrderID
    ,ProductID
    ,OrderQty
    ,RANK() OVER ( ORDER BY OrderQty DESC) RankOrder
FROM Sales.SalesOrderDetail;

--utilizando rows, current row e following para calcular o total de vendas por produto
SELECT
    FORMAT(ModifiedDate, 'dd/MM/yyyy') AS Orderdate
    ,SalesOrderID
    ,ProductID
    ,OrderQty
    ,SUM(OrderQty) OVER (PARTITION BY ProductID ORDER BY ModifiedDate
    ROWS BETWEEN CURRENT ROW AND 2 FOLLOWING) AS TotalOrderQty
FROM sales.SalesOrderDetail;

--totalizando a quantidade de vendas ordernadas por produto e data de modificação
SELECT
    FORMAT(ModifiedDate, 'dd/MM/yyyy') AS Orderdate
    ,SalesOrderID
    ,ProductID
    ,OrderQty
    ,SUM(OrderQty) OVER (PARTITION BY ProductID ORDER BY ModifiedDate) AS TotalOrderQty
FROM sales.SalesOrderDetail;

--encontrando a quantidade de vendas do id do pedido com CTE + window function
WITH salesorderdatails AS (
SELECT
    FORMAT(ModifiedDate, 'dd/MM/yyyy') AS Orderdate
    ,SalesOrderID
    ,ProductID
    ,OrderQty
    ,SUM(OrderQty) OVER (PARTITION BY ProductID ORDER BY ModifiedDate) AS TotalOrderQty
FROM sales.SalesOrderDetail
 )

 SELECT *
 FROM salesorderdatails
 WHERE SalesOrderID = 63334
 ORDER BY Orderdate DESC;

 --encontrando a quantidade de vendas acima de 10 por id do pedido com CTE + window function
WITH salesorderdatails AS (
SELECT
    FORMAT(SOD.ModifiedDate, 'dd/MM/yyyy') AS Orderdate
    ,SOD.SalesOrderID
    ,SOD.ProductID
    ,SOD.OrderQty
    ,P.Name AS ProductName
    ,PS.Name AS ProductSubCategoryName
    ,SUM(SOD.OrderQty) OVER (PARTITION BY SOD.ProductID ORDER BY SOD.ModifiedDate) AS TotalOrderQty
FROM sales.SalesOrderDetail SOD
INNER JOIN Production.Product P ON SOD.ProductID = P.ProductID
INNER JOIN Production.ProductSubcategory PS ON P.ProductSubcategoryID = PS.ProductSubcategoryID
 )

SELECT *
FROM salesorderdatails
WHERE OrderQty >= 10
ORDER BY Orderdate DESC; 


--selecionando e rankeando os produtos mais vendidos
SELECT
    FORMAT(SOD.ModifiedDate, 'dd/MM/yyyy') AS Orderdate
    ,SOD.ProductID
    ,SOD.OrderQty
    ,P.Name AS ProductName
    ,PS.Name AS ProductSubCategoryName
    ,RANK() OVER (ORDER BY SUM(SOD.OrderQty) DESC) AS RankOrder
FROM sales.SalesOrderDetail SOD
INNER JOIN Production.Product P ON SOD.ProductID = P.ProductID
INNER JOIN Production.ProductSubcategory PS ON P.ProductSubcategoryID = PS.ProductSubcategoryID
GROUP BY SOD.SalesOrderID, SOD.ProductID, SOD.OrderQty, P.Name, PS.Name, SOD.ModifiedDate


-- selecionando produtos com preço acima da média da subcategoria
WITH ProdutosComMedia AS (
    SELECT
        p.ProductID,
        p.Name AS Produto,
        sc.Name AS Subcategoria,
        p.ListPrice,
        AVG(p.ListPrice) OVER (PARTITION BY p.ProductSubcategoryID) AS PrecoMedioSubcategoria
    FROM Production.Product AS p
    JOIN Production.ProductSubcategory AS sc
        ON sc.ProductSubcategoryID = p.ProductSubcategoryID
)
SELECT
    Produto,
    Subcategoria,
    ListPrice,
    CAST(PrecoMedioSubcategoria AS DECIMAL(10,2)) AS PrecoMedioSubcategoria
FROM ProdutosComMedia
WHERE ListPrice > PrecoMedioSubcategoria
ORDER BY ListPrice DESC;



--Para cada categoria de produto, mostre os 3 produtos mais vendidos em quantidade (OrderQty), com a posição no ranking.
with base as (
select
	ppr.ProductID 
	,ppr.Name as product_name
	,cast(ppr.ListPrice as decimal (10,2)) as ListPrice
	,cast(sso.UnitPrice as decimal (10,2)) as UnitPrice 
	,cast(sso.LineTotal as decimal (10,2)) as LIneTotal
	,sso.OrderQty 
	,pps.Name as subcategory_name
	,ppc.name as category_name
from AdventureWorks2022.Production.Product ppr
join AdventureWorks2022.sales.SalesOrderDetail sso on sso.ProductID = ppr.ProductID 
join AdventureWorks2022.Production.ProductSubcategory pps on pps.ProductSubcategoryID = ppr.ProductSubcategoryID 
join AdventureWorks2022.Production.ProductCategory ppc on ppc.ProductCategoryID = pps.ProductCategoryID 
)
,ranking as (
	select 
		category_name 
		,subcategory_name 
		,product_name 
		,OrderQty 
		,DENSE_RANK() OVER (PARTITION BY category_name ORDER BY OrderQty DESC) AS position
		,ListPrice
		,UnitPrice
		,LineTotal
	from base 
)
select
	category_name
	,subcategory_name 
	,product_name 
	,position 
	,OrderQty
	,ListPrice
	,UnitPrice
	,LineTotal
from ranking
where position <= 3
order by category_name, subcategory_name, position



-- faturamento total de cada mês e comparação com o mês anterior, mostrando a variação percentual.
with base as (
	select
		year(OrderDate) as YearOrderDate 
		,month(OrderDate) as MonthOrderDate
		,sum(TotalDue) as TotalDue 
	from Sales.SalesOrderHeader
	group by year(OrderDate), month(OrderDate)
)
,comparacao as (
	select
		YearOrderDate
		,MonthOrderDate
		,TotalDue
		,lag(TotalDue) over (order by YearOrderDate , MonthOrderDate) as lastTotalDue
	from base
)
	select
		YearOrderDate 
		,MonthOrderDate 
		,cast(TotalDue as decimal (10,2)) as TotalDue
		,cast(LastTotalDue as decimal (10,2)) as LastTotalDue
		,cast(100 * (TotalDue - LastTotalDue) / NULLIF(LastTotalDue, 0) as decimal (10,2)) as var
	from comparacao 
	order by YearOrderDate, MonthOrderDate;


--Encontrar os 5 produtos mais vendidos por categoria
WITH VendasPorProduto AS (
    SELECT 
        P.ProductID,
        P.Name AS Produto,
        PS.Name AS Categoria,
        COUNT(SD.SalesOrderID) AS TotalVendas,
        RANK() OVER (PARTITION BY PS.Name ORDER BY COUNT(SD.SalesOrderID) DESC) AS Ranking
    FROM Sales.SalesOrderDetail SD
    JOIN Production.Product P ON SD.ProductID = P.ProductID
    JOIN Production.ProductSubcategory PS ON P.ProductSubcategoryID = PS.ProductSubcategoryID
    GROUP BY P.ProductID, P.Name, PS.Name
)
SELECT * 
FROM VendasPorProduto
WHERE Ranking <= 5
ORDER BY Categoria, Ranking;

-- Produtos com preço acima da média
with base as (
select
	ppr.ProductID 
	,ppr.Name as product
	,pps.Name as subcategoryName
	,cast(ppr.ListPrice as decimal (10,2)) as listprice
	,avg(ppr.ListPrice ) over (partition by ppr.ProductSubcategoryID) as avgprice
from AdventureWorks2022.Production.Product ppr 
join AdventureWorks2022.Production.ProductSubcategory pps on ppr.ProductSubcategoryID = pps.ProductSubcategoryID 
)
select
	base.ProductID 
	,base.product 
	,base.subcategoryName 
	,base.listprice 
	,cast(base.avgprice as decimal(10,2)) as avgpriceFinal
from base
where ListPrice > avgprice 
order by subcategoryName, ListPrice desc;
