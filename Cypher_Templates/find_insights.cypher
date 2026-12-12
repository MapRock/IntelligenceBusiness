//Prompt: ["What changed around <<startDate>> through <<endDate>>?", "Find observations about bicycles in the Northwest.", "What remained stable while customer counts fell?"]
//Description: Find previously observed ModelItems by type, overlapping event interval and optional direct QueryDef member and metric IRIs. An empty list leaves that dimension unrestricted. Sentiment is expanded by the skill to insight types and any applicable direction conditions before/after retrieval. This template does not establish causation.
//{"Variable":"<<types>>","Prompt":"Insight type names from the deployed IFA catalog; [] means any. Expand sentiment to types first.","Direction":"Input","Parameter":"types","Type":"list<string>"}
//{"Variable":"<<startDate>>","Prompt":"Inclusive start of event window; ISO date converted to native date; null means no lower bound.","Direction":"Input","Parameter":"startDate","Type":"date|null"}
//{"Variable":"<<endDate>>","Prompt":"Inclusive end of event window; ISO date converted to native date; null means no upper bound.","Direction":"Input","Parameter":"endDate","Type":"date|null"}
//{"Variable":"<<memberIRIs>>","Prompt":"Required direct filter member IRIs; all must match; [] means unrestricted.","Direction":"Input","Parameter":"memberIRIs","Type":"list<string>"}
//{"Variable":"<<metricIRIs>>","Prompt":"Any matching metric Attribute IRI; [] means unrestricted.","Direction":"Input","Parameter":"metricIRIs","Type":"list<string>"}
//{"Variable":"<<limit>>","Prompt":"Positive maximum row count; enforce service maximum.","Direction":"Input","Parameter":"limit","Type":"integer"}
//{"Variable":"QueryDef","Description":"QueryDef Hash.","Direction":"Output"}
//{"Variable":"Subject","Description":"QueryDef Description.","Direction":"Output"}
//{"Variable":"Model","Description":"Model Name.","Direction":"Output"}
//{"Variable":"InsightType","Description":"ModelItem Type.","Direction":"Output"}
//{"Variable":"Observation","Description":"ModelItem Description.","Direction":"Output"}
//{"Variable":"FromDate","Description":"Observed event start/date.","Direction":"Output"}
//{"Variable":"ToDate","Description":"Observed event end/date.","Direction":"Output"}
//{"Variable":"InsightProperties","Description":"All authorized ModelItem properties for model-specific statistics.","Direction":"Output"}
//Review: Illustrative schema from the Word document: Hash, Description, Type, eventStart/eventEnd/eventDate and iri. Map actual properties and relationship paths before execution. Direct filters only; resolve sets and hierarchy scope in adapter. Observation acquisition date, semantic model and magnitude/salience filters require actual schema and model-specific definitions. Unknown event dates are excluded when bounded. Apply additional conditions before limiting if needed.
MATCH (q:QueryDef)--(m:Model)--(i:ModelItem)
WHERE (size($types) = 0 OR i.Type IN $types)
  AND ($endDate IS NULL OR coalesce(i.eventStart,i.eventDate) <= $endDate)
  AND ($startDate IS NULL OR coalesce(i.eventEnd,i.eventDate) >= $startDate)
  AND all(iri IN $memberIRIs WHERE EXISTS {
    MATCH (q)-[:FILTER]-(member:Member) WHERE member.iri = iri
  })
  AND (size($metricIRIs) = 0 OR EXISTS {
    MATCH (q)-[:METRIC]-(a:Attribute) WHERE a.iri IN $metricIRIs
  })
RETURN DISTINCT q.Hash AS QueryDef, q.Description AS Subject,
       m.Name AS Model, i.Type AS InsightType, i.Description AS Observation,
       coalesce(i.eventStart,i.eventDate) AS FromDate,
       coalesce(i.eventEnd,i.eventDate) AS ToDate,
       properties(i) AS InsightProperties
ORDER BY FromDate, QueryDef, InsightType, Observation
LIMIT $limit
