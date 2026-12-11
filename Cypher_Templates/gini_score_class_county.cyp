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