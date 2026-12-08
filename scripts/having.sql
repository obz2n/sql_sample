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
