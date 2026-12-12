//Prompt: ["Return basic statistics for all models for <<attribute>> for measure <<measure>>.", "Show sales statistics by County filter member."]
//Description: Return statistics ModelItems whose names start with Stats. and contain the measure text for QueryDefs filtered by members of the specified attribute.
//{"Variable":"<<attribute>>","Prompt":"Exact attribute Name, e.g. County.","Direction":"Input"}
//{"Variable":"<<measure>>","Prompt":"Substring of ModelItem.Name identifying a measure, e.g. sale_dollars.","Direction":"Input"}
//{"Variable":"CubeName","Description":"Name of the cube linked to the QueryDef.","Direction":"Output"}
//{"Variable":"County","Description":"Name of the requested attribute; legacy alias County, not necessarily a county.","Direction":"Output"}
//{"Variable":"Member","Description":"Name of the filter member.","Direction":"Output"}
//{"Variable":"Model","Description":"Name of the associated Model.","Direction":"Output"}
//{"Variable":"ValueDesc","Description":"Name of the ModelItem.","Direction":"Output"}
//{"Variable":"StDev","Description":"Stored standard deviation.","Direction":"Output"}
//{"Variable":"Count","Description":"Stored observation count.","Direction":"Output"}
//{"Variable":"Mean","Description":"Stored arithmetic mean.","Direction":"Output"}
//{"Variable":"Max","Description":"Stored maximum.","Direction":"Output"}
//{"Variable":"Min","Description":"Stored minimum.","Direction":"Output"}
//{"Variable":"Percentile_25","Description":"Stored 25th percentile.","Direction":"Output"}
//Review: Measure matching is by ModelItem name substring, not a measure identity.
MATCH p=(att:Attribute)--(fmbr:Member)-[:FILTER]-(q:QueryDef)--(n:Model)--(mi:ModelItem), (q)--(cd:Cube)
WHERE 
    mi.Name CONTAINS "<<measure>>"
    AND att.Name="<<attribute>>"
    AND mi.Name STARTS WITH "Stats."
RETURN 
    cd.Name AS CubeName,
    att.Name AS County, 
    fmbr.Name AS Member,
    n.Name AS Model,
    mi.Name AS ValueDesc,
    mi.std AS StDev,
    mi.count AS Count,
    mi.mean AS Mean,
    mi.max AS Max,
    mi.min AS Min,
    mi.Percentile_25 AS Percentile_25