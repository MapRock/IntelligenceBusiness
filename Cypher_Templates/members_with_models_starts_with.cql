//Prompt: Return all model items for members name starting with <<member>>.
MATCH p=(att:Attribute)--(mbr:Member)--(n:ModelItem)--(m:Model)--(q:QueryDef) WHERE mbr.Name  STARTS WITH "<<member>>"
return n.Model, n.Name AS ModelItemName, m.Type AS ModelType, n.Type AS ModelItemType,mbr.Name AS Member,q.Hash AS QueryDefHash,att.Name AS Attribute