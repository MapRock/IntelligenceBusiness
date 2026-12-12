//Prompt: ["Return ModelItems for members whose names <<operator>> <<member>>.", "Find observations for member names containing Bicycles."]
//Description: Return ModelItems linked directly to members whose names satisfy the chosen operator, with Model, QueryDef and Attribute context.
//{"Variable":"<<member>>","Prompt":"Member name or substring/prefix, depending on operator.","Direction":"Input"}
//{"Variable":"<<operator>>","Prompt":"Comparison operator for member Name.","Direction":"Input","Valid":["=","STARTS WITH","CONTAINS"],"Default":"="}
//{"Variable":"n.Model","Description":"Stored Model property on ModelItem; unaliased expression.","Direction":"Output"}
//{"Variable":"ModelItemName","Description":"ModelItem Name.","Direction":"Output"}
//{"Variable":"ModelType","Description":"Model Type.","Direction":"Output"}
//{"Variable":"ModelItemType","Description":"ModelItem Type.","Direction":"Output"}
//{"Variable":"Member","Description":"Member Name.","Direction":"Output"}
//{"Variable":"QueryDefHash","Description":"QueryDef Hash.","Direction":"Output"}
//{"Variable":"Attribute","Description":"Related Attribute Name.","Direction":"Output"}
//Review: Operator is a grammar token, not a bound value; use only exact allowlisted alternatives.
MATCH p=(att:Attribute)--(mbr:Member)--(n:ModelItem)--(m:Model)--(q:QueryDef) WHERE mbr.Name <<operator>> "<<member>>"
return n.Model, n.Name AS ModelItemName, m.Type AS ModelType, n.Type AS ModelItemType,mbr.Name AS Member,q.Hash AS QueryDefHash,att.Name AS Attribute