//Description: Find all models for a member of a particular attribute.
//Prompt: Find all models for the <<attribute>> whose member names contain "<<MemberName>>".
MATCH p=(att:Attribute)--(fmbr:Member)-[:FILTER]-(q:QueryDef)--(n:Model)--(mi:ModelItem), (q)--(cd:Cube)
WHERE 
    fmbr.Name CONTAINS "<<MemberName>>"
    AND att.Name="<<attribute>>"
RETURN 
    cd.Name AS CubeName,
    att.Name AS County, 
    fmbr.Name AS Member,
    n.Name AS Model,
    mi.Name AS ValueDesc,
    mi.value AS Value