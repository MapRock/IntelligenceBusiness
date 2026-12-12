//Prompt: ["Find all models for <<attribute>> whose member names contain <<MemberName>>.", "Show analytical observations for County members containing Ada."]
//Description: Return ModelItems from QueryDefs filtered by a member of the named attribute whose name contains the supplied text.
//{"Variable":"<<attribute>>","Prompt":"Exact attribute Name, e.g. County.","Direction":"Input"}
//{"Variable":"<<MemberName>>","Prompt":"Substring of the filter member Name; e.g. Ada.","Direction":"Input"}
//Review: Name matches may span cubes; County is a legacy output alias.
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