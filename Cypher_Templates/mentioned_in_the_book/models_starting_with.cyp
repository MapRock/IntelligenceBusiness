//Return all models with items starting with Hy-Vee.
MATCH p=(n:ModelItem)-[]-(m:Model) WHERE n.Name STARTS WITH '<<startwith>>' 
return n.Model, n.Name AS ModelItemName, m.Type AS ModelType, n.Type AS ModelItemType