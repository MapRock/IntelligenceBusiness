//Prompt: ["Get parts of a QueryDef with hash <<hash>>: slice, filter and metrics.", "What did this query actually ask for?"]
//Description: Return the Model and connected Member/Attribute names and relationship types for a QueryDef identified by querydef_hash.
//{"Variable":"<<hash>>","Prompt":"Exact querydef_hash property of the QueryDef.","Direction":"Input"}
//{"Variable":"qd_name","Description":"QueryDef Name.","Direction":"Output"}
//{"Variable":"rel_type","Description":"Type of matched relationship.","Direction":"Output"}
//{"Variable":"value","Description":"Related object Name.","Direction":"Output"}
//{"Variable":"value_labels","Description":"Labels of related node.","Direction":"Output"}
//{"Variable":"model","Description":"Associated Model Name.","Direction":"Output"}
//{"Variable":"member","Description":"Related object Name (same expression as value).","Direction":"Output"}
//Review: Verify legacy relationship-type predicate syntax for the target engine; requires an associated Model and does not return source or executable query.
//Parameters: hash is the hash value of a particular QueryDef object.
MATCH (m:Model)--(q:QueryDef{querydef_hash:"<<hash>>"})-[r]-(o) 
WHERE (r:FILTER OR r:SLICE OR r:METRIC) AND (o:Member OR o:Attribute)
return DISTINCT
q.Name AS qd_name,
type(r) AS rel_type,
o.Name As value,
LABELs(o) AS value_labels,
m.Name AS model,
o.Name AS member
