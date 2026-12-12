//Prompt: ["Return all members for <<attribute>>.", "List members of the County attribute."]
//Description: Return member names, cube and attribute properties for members linked to the specified Attribute by MEMBER_OF.
//{"Variable":"<<attribute>>","Prompt":"Exact Name of the Attribute.","Direction":"Input"}
MATCH p=(att:Attribute{Name:"<<attribute>>"})<-[r:MEMBER_OF]-(mbr:Member)
RETURN 
    mbr.Cube AS Cube,
    mbr.Attribute AS Attribute,
    mbr.Name AS Member
