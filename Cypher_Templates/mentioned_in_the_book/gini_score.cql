//Description: Find all gini values for an attribute. A gini score is a metric of the equality of distribution among a set of values.
//Prompt: Find all gini coefficients for <<attribute>> metrics <<metric>>.
//{"Variable":"<<attribute>>","Prompt":"What is the column we're finding a gini score for.","Direction":"Input"}
//{"Variable":"<<metric>>","Prompt":"What is the metric we're finding a gini score for.","Direction":"Input"}
MATCH p=(a:Attribute)--(c:Member)-[:FILTER]-(q:QueryDef)--(n:Model)--(g:ModelItem)--(meas:Attribute) 
WHERE 
    n.Type="Insights" 
    AND a.Name="<<attribute>>"
    AND g.value IS NOT NULL 
    AND meas.Name="<<metric>>"
    // Get only QueryDef nodes where the Only filter is County.
    AND NOT EXISTS {
        MATCH (q)-[:FILTER]-(m:Member)
        WHERE NOT m=c
    }
RETURN 
    c.Name AS <<attribute>>, 
    g.value AS Gini, 
    meas.Name AS metric, 
    q.Hash AS QueryDefHash 
ORDER BY Gini DESC