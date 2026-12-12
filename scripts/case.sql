--Liste nome e preço dos produtos com uma coluna Faixa: "Barato" (até 100), "Médio" (de 100 a 1.000) e "Caro" (acima de 1.000). Ignore produtos com preço zero.
select 
	p.Name 
	,cast(p.ListPrice as decimal(10,2)) 
	,case
		when cast(p.ListPrice as decimal(10,2)) >= 1000 then 'Caro'
		when cast(p.ListPrice as decimal(10,2)) > 100 and p.listprice < 1000 then 'Médio'
		when cast(p.ListPrice as decimal(10,2)) < 100 then 'Barato'
	end as range
from Production.Product p 
where 1=1
and p.ListPrice >= 1