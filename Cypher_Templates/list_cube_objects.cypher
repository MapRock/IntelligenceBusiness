//Prompt: ["List cubes, dimensions and attributes in the ISG.", "Get semantic model metadata to help formulate Cypher."]
//Description: Return cube, dimension, hierarchy and attribute names via DIMENSION_OF and ATTRIBUTE_OF relationships.
//{"Variable":"Schema","Description":"Cube schema.","Direction":"Output"}
//{"Variable":"Cube","Description":"Cube Name.","Direction":"Output"}
//{"Variable":"Hierarchy","Description":"Attribute hierarchy property.","Direction":"Output"}
//{"Variable":"Dimension","Description":"Dimension Name.","Direction":"Output"}
//{"Variable":"Attribute","Description":"Attribute Name.","Direction":"Output"}
MATCH (cube:Cube)-[:DIMENSION_OF]-(dim:Dimension)-[:ATTRIBUTE_OF]-(attr:Attribute)
RETURN cube.Schema AS Schema, cube.Name AS Cube,attr.hierarchy AS Hierarchy, dim.Name AS Dimension, attr.Name AS Attribute
ORDER BY Schema,Cube,Hierarchy, Dimension, Attribute
