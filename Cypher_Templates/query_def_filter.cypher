//Prompt: ["Find queries with a particular <<year>> and <<metric>>.", "Query with sales amount for 2010"]
//Description: This is useful for finding QueryDef objects for a particular measure. Then use the OlapQueriesLib to run the query in Kyvos.
//{"Variable":"<<year>>","Prompt":"Year to search is a member of some date dimension. ex: 1998, 2023, 1997","Direction":"Input"}
//{"Variable":"<<metric>>","Prompt":"Metric name of a measure of some cube.","Direction":"Input"}
//{"Variable":"QueryDefHash","Description":"Query objects that match the filter","Direction":"Output"}
//Review: Direct filter by member Name; no date-dimension or cube identity constraint.
MATCH p=(met)-[m1:METRIC]-(n:QueryDef)-[:FILTER]-(m:Member) WHERE m.Name='<<year>>' AND met.Name="<<metric>>"
RETURN n.Hash AS QueryDefHash

