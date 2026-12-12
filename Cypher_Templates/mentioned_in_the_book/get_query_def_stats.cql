//Prompt: Return basic statistics for querydef named <<hash>>.
MATCH (metric:Attribute)-[:IS]-(stat:ModelItem)-[:MEMBER_OF]-(m:Model)--(q:QueryDef{querydef_hash:"<<hash>>"}) 
WHERE m.Name STARTS WITH "Statistics-"  AND stat.Name STARTS WITH "Stats."
return 
stat.Percentile_25 AS Percentile_25,
stat.Percentile_50 AS Percentile_50,
stat.Percentile_75 AS Percentile_75,
stat.count AS Rows,
stat.max AS Max,
stat.min AS Min,
stat.mean AS Mean,
stat.std AS StDev,
metric.Name AS metric
