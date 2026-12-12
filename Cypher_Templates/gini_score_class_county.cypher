//Prompt: ["Find Gini coefficients for sale_dollars by class and County.", "Compare sales concentration across classes and counties."]
//Description: Return non-null gini.* ModelItem values from Insights Models for sale_dollars where QueryDefs have class and County member filters. All three names are hardcoded.
//{"Variable":"County","Description":"County filter member Name.","Direction":"Output"}
//{"Variable":"Class","Description":"Class filter member Name.","Direction":"Output"}
//{"Variable":"Gini","Description":"Stored Gini value.","Direction":"Output"}
//{"Variable":"Measure","Description":"Metric Attribute Name.","Direction":"Output"}
//{"Variable":"QueryDefHash","Description":"QueryDef Hash.","Direction":"Output"}
MATCH p=(cla:Attribute)--(cl:Member)-[:FILTER]-(q:QueryDef)--(n:Model)--(g:ModelItem)--(meas:Attribute),
      (q)-[:FILTER]-(county:Member)--(ca:Attribute)
WHERE 
    n.Type="Insights" 
    AND cla.Name="class"
    AND g.Name STARTS WITH "gini."
    AND ca.Name="County"
    AND g.value IS NOT NULL 
    AND meas.Name="sale_dollars"
RETURN 
    county.Name AS County, 
    cl.Name AS Class,
    g.value AS Gini, 
    meas.Name AS Measure, 
    q.Hash AS QueryDefHash 
ORDER BY Gini DESC