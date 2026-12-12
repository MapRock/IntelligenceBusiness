# The Insight Space Graph Schema and Vector Embeddings

*Eugene Asahara — Supplement to [Enterprise Intelligence](https://github.com/MapRock/IntelligenceBusiness) (2024)*

The Insight Space Graph (ISG) is the portion of the Enterprise Knowledge Graph (EKG) that retains what has been observed through the ordinary analytical activities of the enterprise. The Knowledge Graph (KG) and Data Catalog (DC) describe the entities, relationships, and data sources of the enterprise. The ISG records what has been observed while analyzing them. In that sense, the former is analogous to semantic memory, and the latter to episodic memory.

The two diagrams below illustrate the logical schema of the ISG and how the objects of that schema can be indexed through vector embeddings. The architecture is independent of any particular BI, graph database, or vector database product.

## 1. The QueryDef and its relationships

![Insight Space Graph schema showing the QueryDef, Data Catalog, mapping objects, models and model items](images/Insight%20Space%20Graph%20Schema%20Mapping%20Diagram.png)

*Figure 1. The ISG schema and its relationships to Data Catalog objects. This is an updated rendition of the schema described in Enterprise Intelligence.*

The central object of the ISG is the **QueryDef**. A QueryDef describes a BI query, retaining enough of its analytical context to understand what was queried and to exercise that query again. It can hold the query code (for example, SQL or MDX), a persistent identifier such as a hash, and a textual description constructed from the constituent parts of the query.

A finding such as an inflection point has little meaning on its own. We need to know what was measured, for which population, at what grain, under which filters, and from what source. The QueryDef supplies that context.

### The parts of a QueryDef

| Relationship | Object referenced | BI semantics |
| --- | --- | --- |
| `SOURCED_FROM` | Cube / Database | The BI data source or semantic model. |
| `DICED` | Attribute / Column / Property | SELECT: dimensional items (grouping axes). |
| `METRIC` | Measure, member, or set representing a value or expression | SELECT: value or function, for example `SUM(Sales)`. |
| `FILTER` | Member or Set | WHERE: the slice of the data. |

These are the conceptual equivalents of the components of a SQL query. MDX expresses similar analytical coordinates through its own syntax. The QueryDef need not be limited to SQL queries, nor does the graph need to duplicate the underlying data.

For example, a query returning weekly active customer counts for bicycles in the Northwest could be described as:

> Count active customers by Calendar Week, filtered to Product Category = Bicycles, Sales Region = Northwest, and September through November 2026, sourced from the Sales semantic model.

The description is not a substitute for the individual relationships and properties of the QueryDef. It is another representation of the same analytical definition.

### Models and ModelItems

When a BI query returns a dataframe, the [Insight Function Array (IFA)](https://eugeneasahara.com/2026/08/26/insight-function-array-how-the-insight-space-graph-notices-remembers-and-connects/) examines it for features such as trends, inflections, outliers, clusters, dominant members, and stability. The retained findings are represented by Models and ModelItems associated with the QueryDef.

A Model is a model **of** a QueryDef. A ModelItem is a finding or constituent of that Model. For example, a Model could describe a line graph and its associated analytical properties, and each ModelItem could describe an inflection point detected in that line. A Model describing a scatter plot could have ModelItems representing clusters or outliers. ModelItems can also refer to the members and sets involved in those findings.

The direction of the relationships is important:

- `(Model)-[:MODEL_OF]->(QueryDef)`
- `(ModelItem)-[:RELATED_TO]->(Model)`

One QueryDef can have many Models, and one Model can have many ModelItems. The arrow direction expresses the meaning of the predicate, independently of its cardinality.

The IFA can retain features that the analyst noticed, features that would have been more apparent in another visualization of the same dataframe, and features that the analyst had no interest in pursuing at the time. Those seemingly extraneous observations may become pertinent clues when somebody else is investigating an entirely different problem. The analysts direct attention into the vast information space; the IFA can retain more of what was exposed by that attention.

## 2. Data Catalog identities and mappings

The blue objects in Figure 1 are Data Catalog objects. They provide identities for the data sources, dimensions, attributes, and members referenced by the ISG. Wherever applicable, those identities can also be linked to the corresponding entities and concepts of the KG.

A dimension in one semantic model need not be the same physical dimension as its counterpart in another model. The same goes for attributes and members. A Mapping object acts as an intermediary, analogous to a mapping table, relating objects of the same type within or across data sources:

```text
Dimension A  --> Mapping --> Dimension B
Attribute A  --> Mapping --> Attribute B
Member A     --> Mapping --> Member B
```

For example, the Sales and Customer Support domains might use different customer identifiers. A member mapping established through master data management can provide a way to relate their observations. Mappings need not all assert equivalence; the mapping semantics can express how the objects correspond. Only a genuine identity mapping should be treated as `sameAs`.

These links allow the ISG to retain the local context in which each observation was acquired while also providing paths into other domains of the enterprise. They do not require the ISG to copy the underlying BI data. The KG, Data Catalog, and ISG remain logical components of the EKG, irrespective of whether they are implemented in separate repositories or a common graph engine.

## 3. Vector embeddings of ISG objects

![Insight Space Graph schema with embeddings for catalog and ISG objects and a vector database](images/Insight%20Space%20Graph%20with%20Embeddings.png)

*Figure 2. Embeddings of textual descriptions provide a fuzzy search mechanism over the objects of the ISG and Data Catalog.*

The vector database is essentially a **fuzzy search mechanism** over the objects of the EKG. As described in the “Vector Database” section of *Enterprise Intelligence*, many kinds of objects and relationships can be rendered as text and transformed into vector embeddings. Figure 2 extends Figure 1 with this capability. The addition of embeddings does not change the underlying schema, relationship directions, or cardinalities.

Just about every type of object in the ISG can have a description suitable for embedding. For example, the following are illustrative descriptions of objects associated with the bicycle customer investigation:

| Object | Example text to embed |
| --- | --- |
| Cube / Database | Sales semantic model containing customer activity, product sales, and revenue by geography and time. |
| Dimension | Sales geography, organized by region and state. |
| Attribute | Active Customer Count, a measure of active customers within the specified period and population. |
| Member | Northwest, a sales region. |
| Mapping | The Northwest region in Sales corresponds to the NW region in Customer Support. |
| Set | The members comprising the Northwest sales region. |
| QueryDef | Weekly active bicycle customer counts in the Northwest, September–November 2026. |
| Model | Line graph analysis of weekly active bicycle customer counts for the Northwest during that period. |
| ModelItem | An 18% step decline in active bicycle customer counts in the Northwest beginning October 12, 2026. |

The description of a ModelItem should incorporate enough of the context of its Model and QueryDef to make the embedding meaningful. Embedding just the words “step decline” would lose much of the context needed to find that observation. Likewise, descriptions of catalog objects can include the data sources or business concepts that qualify their meaning.

An embedding record can be as simple as an object identifier, its description, and the embedding of that description. The identifier ties the record back to the graph object. The same approach extends to descriptions of KG relationships, tuples and objects of the Tuple Correlation Web (TCW), as discussed in the book.

### Finding an observation

Suppose we ask why we are losing bicycle customers in the Northwest. An LLM might formulate a search expression such as “dropping bicycle sales in the Northwest.” A search of the embeddings may find QueryDefs, ModelItems, and other graph objects associated with customer declines, cancellations, or falling sales, even though their descriptions use different terminology.

The similarity scores are clues as to which objects might be pertinent. They do not establish that dropping revenue is the same thing as losing customers, or that any particular observation explains the problem.

Having found the candidate objects, we can use their identifiers to retrieve the actual graph objects, apply precise filters through Cypher, follow relevant relationships, or exercise an associated QueryDef again to obtain current information. Sometimes a straightforward Cypher query is all that is required, without any vector search at all.

The embeddings may be stored and indexed within a graph database or in a separate vector database. In either case, the vector search is an access mechanism. The structured observations, identities, relationships, and analytical context remain in the graph.

## 4. Finding the means of retrieving knowledge

There is another application of vector search in *Enterprise Intelligence*: finding an appropriate **Graph Query Intent Template**. A template has metadata describing example utterances, what the query does, and clues concerning the meaning of its input variables. These descriptions can themselves be embedded and searched for similarity to an inquiry formulated during a RAG process.

There are thus two different things we might be looking for:

| Search target | What we are trying to find |
| --- | --- |
| Descriptions of EKG objects | Something the enterprise knows or has observed. |
| Descriptions and example utterances of query templates | A means of finding something the enterprise knows. |

The ISG Skill supplies an LLM with knowledge of the schema and how to exercise it. Its subskills represent recurring query patterns, much like parameterized stored procedures. For example, the `FindInsights` subskill can retrieve observations by type, date range, measure, and tuple elements. A vector search over the template metadata can help locate an applicable query pattern; a separate vector search over ISG object descriptions can help locate candidate knowledge. Either may be exercised repeatedly during the course of resolving a question.

The ISG Skill does not need to resolve the entire question. It contributes pieces of knowledge to the RAG process that is resolving the question. The following supplement illustrates how those pieces are retrieved and incorporated into the reasoning process: [Exercising the ISG in a RAG Process](../Cypher_Templates/utilization/).

## Related material

- [Enterprise Intelligence repository](https://github.com/MapRock/IntelligenceBusiness) — see the book's sections “Vector Database,” “Prompt Enrichment,” “Query the ISG like any Other Ontology,” and “Graph Query Intent Templates.”
- [Insight Space Graph (March 2022)](https://eugeneasahara.com/2022/03/21/insight-space-graph/)
- [Insight Function Array: How the Insight Space Graph Notices, Remembers, and Connects](https://eugeneasahara.com/2026/08/26/insight-function-array-how-the-insight-space-graph-notices-remembers-and-connects/) — see Table 5 for the properties associated with a QueryDef.
- [System ⅈ: The Default Mode Network of AGI](https://eugeneasahara.com/2026/01/08/system-0-the-default-mode-network-of-agi/) — see the Episodic Memory Exercise.
- [Updating Decision Data Points: Why a Fast Semantic Layer Is Part of the Intelligence Loop](https://eugeneasahara.com/2026/10/28/updating-decision-data-points-why-a-fast-semantic-layer-is-part-of-the-intelligence-loop/)
- [ISG LLM Skill Prompt](ISG_LLM_Skill_Prompt/)
- [Cypher Templates](../Cypher_Templates/)
