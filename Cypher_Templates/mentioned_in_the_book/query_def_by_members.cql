//Prompt: ["Find queries related to cats, red things","Which queries include dogs, cats","Query looking for Eugene ]
//Description: Searches for all queries involving a member.
//{"Variable":"<<member>>", "Prompt":"The subject or object of a prompt","Direction":"Input"}
MATCH (qd1:QueryDef)-[:FILTER_OF]-(f1:Filter)-[:FILTER]-(m1:Member) 
OPTIONAL MATCH (qd2:QueryDef)-[:FILTER_OF]-(f2:Filter)-[:FILTER]-(s2:Set)--(m2:Member) 
OPTIONAL MATCH (qd3:QueryDef)-[:MODEL_OF]-(mdl:Model)-[:OF_MODEL]-(m3:Member) 
RETURN *
LIMIT 500