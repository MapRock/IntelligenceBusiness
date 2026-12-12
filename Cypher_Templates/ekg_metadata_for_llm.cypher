//Prompt: ["Get relationship usage examples for the EKG.", "Show the graph schema and example Cypher to teach an LLM."]
//Description: Return up to 100 documented relationship patterns and their source and target labels, explanations and reverse-match examples from the EKG metadata graph.
//{"Variable":"usage_example","Description":"Stored Cypher example for the relationship.","Direction":"Output"}
//{"Variable":"Reverse","Description":"Generated reverse-direction MATCH example.","Direction":"Output"}
//{"Variable":"FromNode","Description":"Source node label and description.","Direction":"Output"}
//{"Variable":"Relationship","Description":"Relationship label and explanation.","Direction":"Output"}
//{"Variable":"ToNode","Description":"Target node label and description.","Direction":"Output"}
// Get all relationships with usage information for LLM.
// The form returned is easier for LLM to digest as a prompt-engineering task.
//
// Every node type, label is the value to search against.
MATCH p=(f:Node)-[h:HAS_RELATIONSHIP]->(r)-[tar:TARGET]->(t:Node) 
WHERE 
    f.label=tar.from AND
    h.usage_example IS NOT NULL
RETURN 
h.usage_example AS usage_example, // Cypher query example of the relationship.
"MATCH (f:"+t.label+")<-[:"+r.label+"]-(t:"+f.label+")" AS Reverse, 
f.label+': '+f.description AS FromNode,
r.label+': '+COALESCE(h.explanation,'') AS Relationship,
t.label+': '+t.description AS ToNode
LIMIT 100