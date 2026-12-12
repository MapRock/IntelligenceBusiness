//Prompt: ["Find a relationship path between <<StartNodeName>> and <<EndNodeName>>.", "How are these two named objects connected?"]
//Description: Return at most one undirected path of one to fifteen relationships between nodes having the two exact Name values. Not necessarily the shortest path.
//{"Variable":"<<StartNodeName>>","Prompt":"Exact start node Name, not a substring.","Direction":"Input"}
//{"Variable":"<<EndNodeName>>","Prompt":"Exact end node Name, not a substring.","Direction":"Input"}
//{"Variable":"n1","Description":"Start node.","Direction":"Output"}
//{"Variable":"n2","Description":"End node.","Direction":"Output"}
//{"Variable":"r","Description":"Relationships in the matched path.","Direction":"Output"}
//{"Variable":"p","Description":"Matched path.","Direction":"Output"}
//Review: Unrestricted labels/relationship types and 15 hops can be expensive. LIMIT 1 is not a work bound. Require authorization, timeout and unique identity resolution.
//Path linking two cubes with specified start and end names.
//For this query, use only = (not CONTAINS) since this may take a while.
//Should probably do a search for nodes that "CONTAINS" a text, then plug it into here.
MATCH (n1) WHERE n1.Name = "<<StartNodeName>>"
MATCH (n2) WHERE n2.Name = "<<EndNodeName>>"
MATCH p=(n1)-[r*1..15]-(n2)
RETURN * limit 1 //Be sure to limit 1 so it doesn't try to return all the paths