//Prompt: ["Find ModelItems whose names begin with <<startwith>>.", "Return models with items starting with Hy-Vee."]
//Description: Return ModelItems whose Name starts with the supplied text, and their linked Model type.
//{"Variable":"<<startwith>>","Prompt":"Prefix of ModelItem.Name, e.g. Hy-Vee.","Direction":"Input"}
//{"Variable":"n.Model","Description":"Stored Model property on ModelItem; unaliased expression.","Direction":"Output"}
//{"Variable":"ModelItemName","Description":"ModelItem Name.","Direction":"Output"}
//{"Variable":"ModelType","Description":"Model Type.","Direction":"Output"}
//{"Variable":"ModelItemType","Description":"ModelItem Type.","Direction":"Output"}
//Return all models with items starting with Hy-Vee.
MATCH p=(n:ModelItem)-[]-(m:Model) WHERE n.Name STARTS WITH '<<startwith>>' 
return n.Model, n.Name AS ModelItemName, m.Type AS ModelType, n.Type AS ModelItemType