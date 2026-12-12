//Prompt: ["Where else in the Northwest did this occur?", "Find observations for child, parent or sibling members <<scopeMemberIRIs>> while retaining other tuple filters."]
//Description: Retrieve ModelItems for any member in a hierarchy scope already resolved by the semantic model/catalog, while retaining all other supplied direct filter members. No hierarchy relationship is invented; scope resolution is external. Does not infer that a parent observation holds for descendants.
//{"Variable":"<<scopeMemberIRIs>>","Prompt":"Resolved nonempty list of authorized members at target scope (children, parents or siblings).","Direction":"Input","Parameter":"scopeMemberIRIs","Type":"list<string>"}
//{"Variable":"<<retainedMemberIRIs>>","Prompt":"Other tuple member IRIs that must all remain present as direct filters.","Direction":"Input","Parameter":"retainedMemberIRIs","Type":"list<string>"}
//{"Variable":"<<types>>","Prompt":"Allowed insight types; [] means any.","Direction":"Input","Parameter":"types","Type":"list<string>"}
//{"Variable":"<<metricIRIs>>","Prompt":"Allowed measure IRIs; [] means any.","Direction":"Input","Parameter":"metricIRIs","Type":"list<string>"}
//{"Variable":"<<startDate>>","Prompt":"Inclusive event start bound; null unrestricted.","Direction":"Input","Parameter":"startDate","Type":"date|null"}
//{"Variable":"<<endDate>>","Prompt":"Inclusive event end bound; null unrestricted.","Direction":"Input","Parameter":"endDate","Type":"date|null"}
//{"Variable":"<<limit>>","Prompt":"Positive maximum rows.","Direction":"Input","Parameter":"limit","Type":"integer"}
//{"Variable":"ScopeMemberIRI","Description":"Matched hierarchy-scope member IRI.","Direction":"Output"}
//{"Variable":"ScopeMember","Description":"Member Name.","Direction":"Output"}
//{"Variable":"QueryDef","Description":"QueryDef Hash.","Direction":"Output"}
//{"Variable":"Subject","Description":"QueryDef Description.","Direction":"Output"}
//{"Variable":"InsightType","Description":"ModelItem Type.","Direction":"Output"}
//{"Variable":"Observation","Description":"ModelItem Description.","Direction":"Output"}
//{"Variable":"FromDate","Description":"Observed event start/date.","Direction":"Output"}
//{"Variable":"ToDate","Description":"Observed event end/date.","Direction":"Output"}
//Review: Illustrative schema from the Word document: Hash, Description, Type, eventStart/eventEnd/eventDate and iri. Map actual properties and relationship paths before execution. Scope must be resolved against real hierarchy and permissions; direct filter members only, not axis members or sets. Re-query BI if no matching observation exists.
MATCH (q:QueryDef)-[:FILTER]-(scope:Member)
MATCH (q)--(:Model)--(i:ModelItem)
WHERE scope.iri IN $scopeMemberIRIs
  AND all(iri IN $retainedMemberIRIs WHERE EXISTS {
    MATCH (q)-[:FILTER]-(member:Member) WHERE member.iri = iri
  })
  AND (size($types) = 0 OR i.Type IN $types)
  AND (size($metricIRIs) = 0 OR EXISTS {
    MATCH (q)-[:METRIC]-(a:Attribute) WHERE a.iri IN $metricIRIs
  })
  AND ($endDate IS NULL OR coalesce(i.eventStart,i.eventDate) <= $endDate)
  AND ($startDate IS NULL OR coalesce(i.eventEnd,i.eventDate) >= $startDate)
RETURN DISTINCT scope.iri AS ScopeMemberIRI, scope.Name AS ScopeMember,
       q.Hash AS QueryDef, q.Description AS Subject, i.Type AS InsightType,
       i.Description AS Observation, coalesce(i.eventStart,i.eventDate) AS FromDate,
       coalesce(i.eventEnd,i.eventDate) AS ToDate
ORDER BY ScopeMemberIRI, FromDate, QueryDef, Observation
LIMIT $limit
