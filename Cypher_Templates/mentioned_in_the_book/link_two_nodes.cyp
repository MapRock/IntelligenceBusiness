//Path linking two cubes with specified start and end names.
//For this query, use only = (not CONTAINS) since this may take a while.
//Should probably do a search for nodes that "CONTAINS" a text, then plug it into here.
MATCH (n1) WHERE n1.Name = "<<StartNodeName>>"
MATCH (n2) WHERE n2.Name = "<<EndNodeName>>"
MATCH p=(n1)-[r*1..15]-(n2)
RETURN * limit 1 //Be sure to limit 1 so it doesn't try to return all the paths