--Prompt: ["Find customers by commute distance." ]
--Description: This is useful for finding QueryDef objects for a particular measure. Then use the OlapQueriesLib to run the query in Kyvos.
--{"Variable":"<<metric>>","Prompt":"Metric from Adventureworks table-SalesAmount,TaxAmt","Direction":"Input"}
SELECT
	c.CommuteDistance,
	SUM(f.<<metric>>) AS SalesAmount
FROM
	[dbo].[FactInternetSales] f
	JOIN [dbo].[DimCustomer] c ON c.CustomerKey=f.CustomerKey
GROUP BY
	c.CommuteDistance
