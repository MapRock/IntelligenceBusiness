//Prompt: ["Find ModelItems whose names begin with <<startwith>>.", "Return models with items starting with Hy-Vee."]
//Description: Return ModelItems whose Name starts with the supplied text, and their linked Model type.
//{"Variable":"<<startwith>>","Prompt":"Prefix of ModelItem.Name, e.g. Hy-Vee.","Direction":"Input"}
//Return all models with items starting with Hy-Vee.
MATCH p=(n:ModelItem)-[]-(m:Model) WHERE n.Name STARTS WITH '<<startwith>>' 
return n.Model, n.Name AS ModelItemName, m.Type AS ModelType, n.Type AS ModelItemType