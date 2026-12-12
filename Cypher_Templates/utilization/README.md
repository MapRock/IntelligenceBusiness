# Exercising the Insight Space Graph in a RAG Process

This diagram illustrates how the [Graph Query Intent Templates](../) described in my book, *Enterprise Intelligence* (2024), can be exercised by an LLM as part of a Retrieval-Augmented Generation (RAG) process. The Cypher templates serve as subskills of a broader Insight Space Graph (ISG) Skill.

![Exercising the Insight Space Graph in a RAG process: the LLM retrieves first-class business knowledge from the Knowledge Graph and Data Catalog, and previously acquired analytical observations from the ISG through the ISG Skill and Cypher query templates.](./ISG_RAG.png)

*Figure 1 — The ISG contributes the accumulated analytical experience of the enterprise to the resolution of a question.*

## The Knowledge Returned to the RAG Process

There are two kinds of knowledge illustrated in Figure 1. Both are part of the broader Enterprise Knowledge Graph (EKG) pattern:

- **First-class knowledge — Knowledge Graph (KG) and Data Catalog (DC).** The domain ontologies, broader graph knowledge, and catalog metadata describe how the enterprise and the world around it are organized, including the relationships among business entities and the data objects through which those entities are represented.
- **Second-class knowledge — Insight Space Graph (ISG).** The ISG records what has been observed while analyzing the enterprise. A QueryDef retains what was queried, including its analytical context and the means of exercising the query again. Its associated Models and ModelItems describe the features detected in the result set.

The ISG is analogous to the episodic memory of the enterprise. Hundreds or thousands of analysts direct their attention to different portions of the vast enterprise information space for different reasons. The [Insight Function Array (IFA)](https://eugeneasahara.com/2026/08/26/insight-function-array-how-the-insight-space-graph-notices-remembers-and-connects/) captures not only what those analysts found interesting, but also what they could have found interesting. An observation of little interest to one analyst may become a significant clue in another investigation.

The KG/DC and ISG are depicted as separate retrieval targets. Both contribute knowledge to the LLM services of the RAG process. The diagram is a logical architecture, not a prescription for physical storage or a particular graph database. The Tuple Correlation Web (TCW), another component of the EKG, is outside the scope of this illustration.

## The ISG Skill and its Subskills

The [ISG Skill prompt and implementation guide](../../blog_supplements/ISG_LLM_Skill_Prompt/) teach an LLM about the ISG schema, how to exercise it, and how to interpret the results. The individual `.cypher` files in the [parent directory](../) describe reusable query patterns — subskills of the ISG Skill, much like parameterized stored procedures.

There are two different uses of the word *prompt* here. The main ISG Skill prompt is an instruction to the LLM. The `Prompt` metadata in a Cypher template is **not** an instruction prompt. It is a collection of example utterances providing clues as to the kinds of inquiries for which that query might supply information. The `Prompt` associated with each `<<variable>>` provides further semantic clues about the parameter, how it might be expressed or implied in an inquiry, and therefore whether the template might be pertinent.

For example, the template's utterances may be embedded and indexed for similarity search. An LLM can use those matches, the descriptions, and the variable clues to select a template and determine its parameter values. The query is then executed by an authorized graph service, returning observations and their QueryDef context, generally as a table.

See the [Cypher Templates README](../README.md) for the metadata convention and parameter-binding instructions.

## An Example of the Reasoning Process

Suppose a user asks, “Why are we losing bicycle customers in the Northwest?”

1. The RAG process determines what information it needs and exercises the ISG Skill. It may use [FindInsights](../find_insights.cypher) to retrieve observations about bicycles and the Northwest. For example, the observations might include a decline in customer counts on October 12 and relatively stable revenue per customer and delivery times.
2. The LLM now has a date around which to investigate. It exercises FindInsights again, this time without restricting the search to bicycles, the Northwest, or even the Sales domain. Among the observations might be an increase in searches for ApexOne in Marketing and a change in the dominant cancellation reason in Customer Service.
3. The LLM may request first-class knowledge from the KG/DC to determine what ApexOne is. If it is a competing bicycle brand, the observations collectively suggest a possible explanation — not proof of causation.
4. The LLM determines what else needs to be known. It might [drill on a tuple element](../drill_on_tuple_elements.cypher) to examine related geographical members, or retrieve a QueryDef to [reobserve](../reobserve.cypher) the enterprise through the BI data source.

This is somewhat like a war room, where people from different parts of the enterprise contribute what they have seen. The significance of an observation may only emerge when it is considered alongside observations from other domains.

The ISG Skill does not need to resolve the entire question. It contributes pieces of knowledge to the process that is resolving the question. The RAG process can exercise it repeatedly, alongside other skills and information sources, as its information requirements evolve. The illustration is not a prescribed sequence of operations.

## Implementation

Supply the ISG Skill with the actual graph schema, insight-type definitions, query templates, and authorized execution tools. Some subskills involve more than a Cypher query. For example, [FindSimilarInsights](../find_similar_insights.cypher) retrieves the structured graph objects corresponding to vector search results; the vector search itself is a companion service. Reobserve requires execution through the associated BI data source, and dimensional drilling may require hierarchy resolution.

The new templates are illustrative and must be reconciled with the deployed schema. They have not been execution-tested against a running graph. The [ISG Skill implementation guide](../../blog_supplements/ISG_LLM_Skill_Prompt/) covers these implementation details in more depth.

## Further Reading

- *[Enterprise Intelligence](https://technicspub.com/enterprise-intelligence/)* (2024), particularly **The Insight Space Graph** (p. 271), **Prompt Enrichment**, **Query the ISG like any Other Ontology**, and **Graph Query Intent Templates** (p. 449).
- [Insight Space Graph](https://eugeneasahara.com/2022/03/21/insight-space-graph/) — March 2022.
- [Insight Function Array: How the Insight Space Graph Notices, Remembers, and Connects](https://eugeneasahara.com/2026/08/26/insight-function-array-how-the-insight-space-graph-notices-remembers-and-connects/) — August 2026; see “From a Transient Query to a Persisted QueryDef.”
- [Updating Decision Data Points: Why a Fast Semantic Layer Is Part of the Intelligence Loop](https://eugeneasahara.com/2026/10/28/updating-decision-data-points-why-a-fast-semantic-layer-is-part-of-the-intelligence-loop/) — October 2026.
