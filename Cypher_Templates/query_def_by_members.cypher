//Prompt: ["Find queries involving <<member>>.", "Which queries include cats?"]
//Description: Original scaffold matches direct-filter, set-filter and model-member patterns and returns all bound objects. The declared member parameter is not applied in the query body.
//{"Variable":"<<member>>","Prompt":"Intended member search text; UNUSED in original query. Do not execute as a member-search tool.","Direction":"Input"}
//{"Variable":"qd1","Description":"QueryDef in direct-filter match.","Direction":"Output"}
//{"Variable":"f1","Description":"Direct Filter.","Direction":"Output"}
//{"Variable":"m1","Description":"Direct filter Member.","Direction":"Output"}
//{"Variable":"qd2","Description":"QueryDef in optional set-filter match.","Direction":"Output"}
//{"Variable":"f2","Description":"Set Filter.","Direction":"Output"}
//{"Variable":"s2","Description":"Set.","Direction":"Output"}
//{"Variable":"m2","Description":"Set Member.","Direction":"Output"}
//{"Variable":"qd3","Description":"QueryDef in optional model-member match.","Direction":"Output"}
//{"Variable":"mdl","Description":"Model.","Direction":"Output"}
//{"Variable":"m3","Description":"Model Member.","Direction":"Output"}
//Review: Do not register this legacy scaffold as callable: member is unused and independent OPTIONAL MATCH clauses can create Cartesian products. Use query_def_by_members_parameterized.cypher instead.
MATCH (qd1:QueryDef)-[:FILTER_OF]-(f1:Filter)-[:FILTER]-(m1:Member) 
OPTIONAL MATCH (qd2:QueryDef)-[:FILTER_OF]-(f2:Filter)-[:FILTER]-(s2:Set)--(m2:Member) 
OPTIONAL MATCH (qd3:QueryDef)-[:MODEL_OF]-(mdl:Model)-[:OF_MODEL]-(m3:Member) 
RETURN *
LIMIT 500