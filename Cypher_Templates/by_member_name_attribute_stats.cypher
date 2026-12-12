//Prompt: ["Return basic statistics for all models for <<attribute>> for measure <<measure>>.", "Show sales statistics by County filter member."]
//Description: Return statistics ModelItems whose names start with Stats. and contain the measure text for QueryDefs filtered by members of the specified attribute.
//{"Variable":"<<attribute>>","Prompt":"Exact attribute Name, e.g. County.","Direction":"Input"}
//{"Variable":"<<measure>>","Prompt":"Substring of ModelItem.Name identifying a measure, e.g. sale_dollars.","Direction":"Input"}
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