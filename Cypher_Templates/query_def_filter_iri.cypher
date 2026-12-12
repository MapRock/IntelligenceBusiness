//Prompt: ["Find QueryDefs for measure <<metricIRI>> and member <<memberIRI>>.", "Which analytical queries involve this measure and this filter member?"]
//Description: IRI-based adaptation of query_def_filter from page 9 of the Word document. Match governed metric and direct member identities instead of display names.
//{"Variable":"<<metricIRI>>","Prompt":"Exact governed measure Attribute IRI.","Direction":"Input","Parameter":"metricIRI","Type":"string"}
//{"Variable":"<<memberIRI>>","Prompt":"Exact governed filter Member IRI.","Direction":"Input","Parameter":"memberIRI","Type":"string"}
//{"Variable":"<<limit>>","Prompt":"Positive maximum number of rows.","Direction":"Input","Parameter":"limit","Type":"integer"}
//{"Variable":"QueryDef","Description":"QueryDef Hash.","Direction":"Output"}
//{"Variable":"Subject","Description":"QueryDef Description.","Direction":"Output"}
//Review: Illustrative schema from the Word document: Hash, Description, Type, eventStart/eventEnd/eventDate and iri. Map actual properties and relationship paths before execution. Direct filters only.
MATCH (a:Attribute)-[:METRIC]-(q:QueryDef)-[:FILTER]-(m:Member)
WHERE a.iri = $metricIRI AND m.iri = $memberIRI
RETURN DISTINCT q.Hash AS QueryDef, q.Description AS Subject
ORDER BY QueryDef
LIMIT $limit
