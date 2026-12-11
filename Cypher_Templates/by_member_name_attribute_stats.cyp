//Description: Find all models for a member of a particular attribute.
//Prompt: Return basic statistics for all models for the <<attribute>> for the measure "<<measure>>".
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