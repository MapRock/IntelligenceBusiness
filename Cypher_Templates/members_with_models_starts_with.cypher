//Prompt: ["Return ModelItems for member names starting with <<member>>.", "Find observations for members beginning with North."]
//Description: Return ModelItems connected to Member nodes whose names start with the provided prefix, with Model and QueryDef context.
//{"Variable":"<<member>>","Prompt":"Member Name prefix.","Direction":"Input"}
//{"Variable":"n.Model","Description":"Stored Model property on ModelItem; unaliased expression.","Direction":"Output"}
//{"Variable":"ModelItemName","Description":"ModelItem Name.","Direction":"Output"}
//{"Variable":"ModelType","Description":"Model Type.","Direction":"Output"}
//{"Variable":"ModelItemType","Description":"ModelItem Type.","Direction":"Output"}
//{"Variable":"Member","Description":"Member Name.","Direction":"Output"}
//{"Variable":"QueryDefHash","Description":"QueryDef Hash.","Direction":"Output"}
//{"Variable":"Attribute","Description":"Related Attribute Name.","Direction":"Output"}
MATCH p=(att:Attribute)--(mbr:Member)--(n:ModelItem)--(m:Model)--(q:QueryDef) WHERE mbr.Name  STARTS WITH "<<member>>"
return n.Model, n.Name AS ModelItemName, m.Type AS ModelType, n.Type AS ModelItemType,mbr.Name AS Member,q.Hash AS QueryDefHash,att.Name AS Attribute