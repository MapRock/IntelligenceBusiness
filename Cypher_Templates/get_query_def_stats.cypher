//Prompt: ["Return basic statistics for QueryDef hash <<hash>>.", "What statistics were retained for this analytical query?"]
//Description: Return statistics ModelItems associated with the specified QueryDef querydef_hash and metric Attribute.
//{"Variable":"<<hash>>","Prompt":"Exact querydef_hash property; not necessarily Name or Hash.","Direction":"Input"}
//{"Variable":"Percentile_25","Description":"25th percentile.","Direction":"Output"}
//{"Variable":"Percentile_50","Description":"Median.","Direction":"Output"}
//{"Variable":"Percentile_75","Description":"75th percentile.","Direction":"Output"}
//{"Variable":"Rows","Description":"Stored count.","Direction":"Output"}
//{"Variable":"Max","Description":"Maximum.","Direction":"Output"}
//{"Variable":"Min","Description":"Minimum.","Direction":"Output"}
//{"Variable":"Mean","Description":"Arithmetic mean.","Direction":"Output"}
//{"Variable":"StDev","Description":"Standard deviation.","Direction":"Output"}
//{"Variable":"metric","Description":"Name of the metric Attribute.","Direction":"Output"}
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
