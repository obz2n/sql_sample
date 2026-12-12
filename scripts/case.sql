--Liste nome e preço dos produtos com uma coluna Faixa: "Barato" (até 100), "Médio" (de 100 a 1.000) e "Caro" (acima de 1.000). Ignore produtos com preço zero.
select 
	p.Name 
	,p.ListPrice 
	,case
		when p.ListPrice >= 1000 then 'Caro'
		when p.ListPrice > 100 and p.listprice < 1000 then 'Médio'
		when p.ListPrice < 100 then 'Barato'
	end
from Production.Product p 
where 1=1
and p.ListPrice >= 1