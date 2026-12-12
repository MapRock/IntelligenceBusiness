//Prompt: ["Get EKG object descriptions for embeddings.", "Export QueryDef, Set and Filter text for semantic indexing."]
//Description: Return text, node type and key for QueryDefs linked to Catalogs, Sets and Filters. The commented column branch is an optional export.
//{"Variable":"text","Description":"Description to embed, with object context.","Direction":"Output"}
//{"Variable":"node_type","Description":"First label of the source graph node.","Direction":"Output"}
//{"Variable":"uniqueKey","Description":"QueryDefID for QueryDefs or uniqueKey for other objects; retain node_type with key.","Direction":"Output"}
//Review: No vector search or embeddings are performed by this query; export may be large.
/*
Used to create a list for descriptions of objects in the EKG for LLM embeddings.
*/
MATCH (n:QueryDef)-[:QUERY_OF]->(cat:Catalog)
RETURN 
'Catalog: '+cat.label+' Query: '+n.Description AS text, 
head(labels(n)) AS node_type,
n.QueryDefID AS uniqueKey
UNION
MATCH (s:Set)
RETURN 
'Set of members: '+s.Description AS text, 
head(labels(s))AS node_type,
s.uniqueKey AS uniqueKey
// Comment of uncomment the following lines to include the description of the columns in the EKG. There can be very many.
//UNION
//MATCH (col:Column)--(tbl:Table)
//RETURN 
//'Table:'+tbl.label+' Column: '+COALESCE(col.Description,col.label) AS text, 
//head(labels(col))AS node_type,
//col.uniqueKey AS uniqueKey
UNION
MATCH (flt:Filter)
RETURN 
'Filter: '+flt.description AS text, 
head(labels(flt))AS node_type,
flt.uniqueKey AS uniqueKey






