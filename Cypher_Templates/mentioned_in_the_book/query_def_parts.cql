//Prompt: Get parts of a querydef node named <<hash>> - slice, filter, metrics.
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
