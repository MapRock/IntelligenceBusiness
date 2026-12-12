//Prompt: Compares the similarity between two QueryDef nodes: <<querydef1>> and <<querydef2>>
//Parameters: Name property of two querydefs we're comparing; querydef1, querydef2
MATCH (q1:QueryDef {Name: '<<querydef1>>'})-[:SLICE|FILTER|METRIC]->(a1)
MATCH (q2:QueryDef {Name: '<<querydef2>>'})-[:SLICE|FILTER|METRIC]->(a2)
WITH collect(a1) as q1Attributes, collect(a2) as q2Attributes
RETURN gds.alpha.similarity.jaccard([x IN q1Attributes | id(x)], [x IN q2Attributes | id(x)]) as similarity