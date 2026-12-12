//Prompt: ["Compare the similarity of QueryDefs <<querydef1>> and <<querydef2>>.", "How similar are these two analytical queries?"]
//Description: Calculate Jaccard similarity over nodes connected to each QueryDef by outgoing SLICE, FILTER or METRIC edges, using the legacy GDS alpha function.
//{"Variable":"<<querydef1>>","Prompt":"Exact Name property of first QueryDef.","Direction":"Input"}
//{"Variable":"<<querydef2>>","Prompt":"Exact Name property of second QueryDef.","Direction":"Input"}
//{"Variable":"similarity","Description":"Jaccard similarity of the two sets of connected node IDs.","Direction":"Output"}
//Review: Requires the legacy Neo4j GDS alpha function; verify availability and direction of edges. Not similarity of result values.
//Parameters: Name property of two querydefs we're comparing; querydef1, querydef2
MATCH (q1:QueryDef {Name: '<<querydef1>>'})-[:SLICE|FILTER|METRIC]->(a1)
MATCH (q2:QueryDef {Name: '<<querydef2>>'})-[:SLICE|FILTER|METRIC]->(a2)
WITH collect(a1) as q1Attributes, collect(a2) as q2Attributes
RETURN gds.alpha.similarity.jaccard([x IN q1Attributes | id(x)], [x IN q2Attributes | id(x)]) as similarity