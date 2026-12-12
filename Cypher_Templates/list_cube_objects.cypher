//Prompt: ["List cubes, dimensions and attributes in the ISG.", "Get semantic model metadata to help formulate Cypher."]
//Description: Return cube, dimension, hierarchy and attribute names via DIMENSION_OF and ATTRIBUTE_OF relationships.
MATCH (cube:Cube)-[:DIMENSION_OF]-(dim:Dimension)-[:ATTRIBUTE_OF]-(attr:Attribute)
RETURN cube.Schema AS Schema, cube.Name AS Cube,attr.hierarchy AS Hierarchy, dim.Name AS Dimension, attr.Name AS Attribute
ORDER BY Schema,Cube,Hierarchy, Dimension, Attribute
