//Prompt: ["Find all gini coefficients for <<attribute>> and metric <<metric>>.", "Compare distribution concentration across County members for sale_dollars."]
//Description: Return non-null values from Insights Models associated with the named metric and a single direct filter member of the named attribute, ranked descending. Intended to retrieve Gini coefficients.
//{"Variable":"<<attribute>>","Prompt":"Exact attribute Name; also used as an output column identifier. Must be an approved safe identifier.","Direction":"Input"}
//{"Variable":"<<metric>>","Prompt":"Exact metric Attribute Name.","Direction":"Input"}
//{"Variable":"<<attribute>>","Description":"Name of the filter member; output alias is the substituted attribute identifier.","Direction":"Output"}
//{"Variable":"Gini","Description":"Stored ModelItem value; original query does not enforce a Gini-specific name.","Direction":"Output"}
//{"Variable":"metric","Description":"Metric Attribute Name.","Direction":"Output"}
//{"Variable":"QueryDefHash","Description":"Hash of associated QueryDef.","Direction":"Output"}
//Review: Original query does not filter g.Name for gini.; do not register as a reliable Gini tool until corrected/validated. Only direct FILTER Member edges are checked.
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