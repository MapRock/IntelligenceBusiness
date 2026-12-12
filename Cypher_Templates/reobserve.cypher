//Prompt: ["Is observation from <<queryDefHash>> still happening?", "Retrieve the original analytical query so it can be rerun or refreshed."]
//Description: Retrieve the QueryDef properties and directly linked source, dice, slice, metric and filter metadata for re-observation. The BI service must reconstruct/execute the query, reassess with the IFA and store a new observation; this read-only Cypher query does not perform those actions.
//{"Variable":"<<queryDefHash>>","Prompt":"Exact QueryDef Hash, resolved in current graph.","Direction":"Input","Parameter":"queryDefHash","Type":"string"}
//{"Variable":"QueryDef","Description":"QueryDef Hash.","Direction":"Output"}
//{"Variable":"QueryDefinition","Description":"Authorized QueryDef properties, including executable representation if stored.","Direction":"Output"}
//{"Variable":"Parts","Description":"List of relationship types, node labels and authorized metadata properties for query parts.","Direction":"Output"}
//Review: Illustrative schema from the Word document: Hash, Description, Type, eventStart/eventEnd/eventDate and iri. Map actual properties and relationship paths before execution. Source/dice relationship labels adapted from figure and legacy templates; verify actual storage and executable query field. Nested filter/set expansion and refresh policy belong to the BI adapter. No writes or BI execution.
MATCH (q:QueryDef {Hash: $queryDefHash})
OPTIONAL MATCH (q)-[r]-(part)
WHERE type(r) IN ['SOURCED_FROM','DICED','DICE','SLICE','FILTER','METRIC','FILTER_OF','QUERY_OF']
WITH q, collect(DISTINCT CASE WHEN part IS NULL THEN null ELSE {
  relationship: type(r), labels: labels(part), metadata: properties(part)
} END) AS parts
RETURN q.Hash AS QueryDef, properties(q) AS QueryDefinition, parts AS Parts
