//Prompt: ["Find observations similar to dropping bicycle sales in the Northwest.", "Retrieve structured observations for semantic search candidates <<candidates>>."]
//Description: Hydrate authorized vector-search candidates with QueryDef context and ModelItems. The vector search and embedding generation occur outside this query; similarity is not proof of factual equivalence. Candidate maps identify a QueryDef and optionally a particular ModelItem.
//{"Variable":"<<candidates>>","Prompt":"Ranked maps {queryDefHash, modelItemKey, score}; null modelItemKey means a QueryDef hit; score from vector backend.","Direction":"Input","Parameter":"candidates","Type":"list<map>"}
//{"Variable":"<<limit>>","Prompt":"Positive maximum number of result rows.","Direction":"Input","Parameter":"limit","Type":"integer"}
//{"Variable":"QueryDef","Description":"QueryDef Hash.","Direction":"Output"}
//{"Variable":"Subject","Description":"QueryDef Description.","Direction":"Output"}
//{"Variable":"Model","Description":"Associated Model Name, null for QueryDef-only hit.","Direction":"Output"}
//{"Variable":"ModelItemKey","Description":"Matched ModelItem uniqueKey, null for QueryDef-only hit.","Direction":"Output"}
//{"Variable":"InsightType","Description":"ModelItem Type.","Direction":"Output"}
//{"Variable":"Observation","Description":"ModelItem Description.","Direction":"Output"}
//{"Variable":"Similarity","Description":"Backend-provided retrieval score.","Direction":"Output"}
//Review: Illustrative schema from the Word document: Hash, Description, Type, eventStart/eventEnd/eventDate and iri. Map actual properties and relationship paths before execution. ModelItem.uniqueKey is proposed; vector index must preserve QueryDef and ModelItem identity. QueryDef-only hits return context without expanding all observations. No vendor-specific vector procedure assumed.
UNWIND $candidates AS candidate
MATCH (q:QueryDef {Hash: candidate.queryDefHash})
OPTIONAL MATCH (q)--(m:Model)--(i:ModelItem)
WHERE candidate.modelItemKey IS NOT NULL AND i.uniqueKey = candidate.modelItemKey
WITH candidate, q, m, i
WHERE candidate.modelItemKey IS NULL OR i IS NOT NULL
RETURN DISTINCT q.Hash AS QueryDef, q.Description AS Subject,
       m.Name AS Model, i.uniqueKey AS ModelItemKey,
       i.Type AS InsightType, i.Description AS Observation,
       candidate.score AS Similarity
ORDER BY Similarity DESC, QueryDef, ModelItemKey
LIMIT $limit
