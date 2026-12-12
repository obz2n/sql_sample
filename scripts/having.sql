-- total vendido por territorio que so passaram por 5k
select
	ste.Name 
	,ste.CountryRegionCode 
	,sum(soh.TotalDue ) as totalSale
from AdventureWorks2022.Sales.SalesOrderHeader soh 
join AdventureWorks2022.Sales.SalesTerritory ste on ste.TerritoryID = soh.TerritoryID 
group by ste.Name, ste.CountryRegionCode 
having sum(soh.TotalDue ) > 5000.000
order by totalSale desc 


--Liste o nome de cada fornecedor (vendor) com a quantidade de produtos distintos que ele fornece, mostrando só quem fornece mais de 3.
select distinct
	v.Name 
	,v.AccountNumber 
	,count(pv.ProductID ) as totalProducts
from Purchasing.Vendor v 
join Purchasing.ProductVendor pv on pv.BusinessEntityID = v.BusinessEntityID 
group by v.Name, v.AccountNumber 
having count(pv.ProductID ) > 3
order by totalProducts desc;
