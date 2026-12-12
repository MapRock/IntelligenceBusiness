//Prompt: ["Find queries related to <<member>>.", "Which queries involve cats or red things?"]
//Description: Replacement for the original member-search scaffold. Find QueryDefs matching a member Name substring through the original FILTER_OF/FILTER, Set or MODEL_OF/OF_MODEL patterns. Each branch is independently constrained; no Cartesian product.
//{"Variable":"<<member>>","Prompt":"Nonempty member Name substring; case-insensitive. Use governed identity variant when available.","Direction":"Input","Parameter":"member","Type":"string"}
//{"Variable":"<<limit>>","Prompt":"Positive maximum result count.","Direction":"Input","Parameter":"limit","Type":"integer"}
//{"Variable":"QueryDef","Description":"QueryDef node; identity/property names vary in legacy catalog.","Direction":"Output"}
//{"Variable":"Member","Description":"Matched Member node.","Direction":"Output"}
//{"Variable":"MatchKind","Description":"DirectFilter, SetFilter or ModelMember.","Direction":"Output"}
//Review: Uses original newer scaffold relationships; verify Member.Name versus label in deployed graph. Empty input must be rejected. Not a claim all matching query forms are covered.
CALL {
  MATCH (q:QueryDef)-[:FILTER_OF]-(:Filter)-[:FILTER]-(m:Member)
  WHERE toLower(m.Name) CONTAINS toLower($member)
  RETURN q AS QueryDef, m AS Member, 'DirectFilter' AS MatchKind
  UNION
  MATCH (q:QueryDef)-[:FILTER_OF]-(:Filter)-[:FILTER]-(:Set)--(m:Member)
  WHERE toLower(m.Name) CONTAINS toLower($member)
  RETURN q AS QueryDef, m AS Member, 'SetFilter' AS MatchKind
  UNION
  MATCH (q:QueryDef)-[:MODEL_OF]-(:Model)-[:OF_MODEL]-(m:Member)
  WHERE toLower(m.Name) CONTAINS toLower($member)
  RETURN q AS QueryDef, m AS Member, 'ModelMember' AS MatchKind
}
RETURN DISTINCT QueryDef, Member, MatchKind
LIMIT $limit
