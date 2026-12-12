//Prompt: ["Return basic statistics for QueryDef hash <<hash>>.", "What statistics were retained for this analytical query?"]
//Description: Return statistics ModelItems associated with the specified QueryDef querydef_hash and metric Attribute.
//{"Variable":"<<hash>>","Prompt":"Exact querydef_hash property; not necessarily Name or Hash.","Direction":"Input"}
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
