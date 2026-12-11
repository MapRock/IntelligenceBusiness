//Prompt: Return all model items for members with <<member>> or starting or contains.
//{"Variable":"<<member>>", "Prompt":"A member name or part of member name is <<operator>> is STARTS WITH or CONTAINS."}
//{"Variable":"<<operator>>","Valid":["=", "STARTS WITH", "CONTAINS"],"Default":"=","Prompt":"Operator to equate the name"}
MATCH p=(att:Attribute)--(mbr:Member)--(n:ModelItem)--(m:Model)--(q:QueryDef) WHERE mbr.Name <<operator>> "<<member>>"
return n.Model, n.Name AS ModelItemName, m.Type AS ModelType, n.Type AS ModelItemType,mbr.Name AS Member,q.Hash AS QueryDefHash,att.Name AS Attribute