//Prompt: Return all members for the <<attribute>>.
MATCH p=(att:Attribute{Name:"<<attribute>>"})<-[r:MEMBER_OF]-(mbr:Member)
RETURN 
    mbr.Cube AS Cube,
    mbr.Attribute AS Attribute,
    mbr.Name AS Member
