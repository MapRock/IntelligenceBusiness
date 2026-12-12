//Prompt: ["Inspect the legacy member-query relationship scaffold."]
//Description: Original scaffold matches direct-filter, set-filter and model-member patterns and returns all bound objects. The query body does not apply a member parameter.
//Review: Do not register this legacy scaffold as callable: member is unused and independent OPTIONAL MATCH clauses can create Cartesian products. Use query_def_by_members_parameterized.cypher instead.
MATCH (qd1:QueryDef)-[:FILTER_OF]-(f1:Filter)-[:FILTER]-(m1:Member) 
OPTIONAL MATCH (qd2:QueryDef)-[:FILTER_OF]-(f2:Filter)-[:FILTER]-(s2:Set)--(m2:Member) 
OPTIONAL MATCH (qd3:QueryDef)-[:MODEL_OF]-(mdl:Model)-[:OF_MODEL]-(m3:Member) 
RETURN *
LIMIT 500