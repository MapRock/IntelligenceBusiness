//Prompt: Get the cube, dimensions, and attributes in the ISG. Good for feeding to LLM to write Cypher.
MATCH (cube:Cube)-[:DIMENSION_OF]-(dim:Dimension)-[:ATTRIBUTE_OF]-(attr:Attribute)
RETURN cube.Schema AS Schema, cube.Name AS Cube,attr.hierarchy AS Hierarchy, dim.Name AS Dimension, attr.Name AS Attribute
ORDER BY Schema,Cube,Hierarchy, Dimension, Attribute
