//Prompt: ["Return ModelItems for member names starting with <<member>>.", "Find observations for members beginning with North."]
//Description: Return ModelItems connected to Member nodes whose names start with the provided prefix, with Model and QueryDef context.
//{"Variable":"<<member>>","Prompt":"Member Name prefix.","Direction":"Input"}
MATCH p=(att:Attribute)--(mbr:Member)--(n:ModelItem)--(m:Model)--(q:QueryDef) WHERE mbr.Name  STARTS WITH "<<member>>"
return n.Model, n.Name AS ModelItemName, m.Type AS ModelType, n.Type AS ModelItemType,mbr.Name AS Member,q.Hash AS QueryDefHash,att.Name AS Attribute