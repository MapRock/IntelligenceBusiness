# Implementing the ISG Skill

Companion to [`ISG_SKILL.md`](ISG_SKILL.md) and *Enterprise Intelligence* by Eugene Asahara (2024).

## Background

The Insight Space Graph (ISG) is a component of the Enterprise Knowledge Graph (EKG) architecture described in *Enterprise Intelligence*. The ISG is not a new way to represent all enterprise data. It is a record of what was queried and what was observed during analytical activity across the enterprise.

In traditional BI, much of the reasoning occurs in the heads of human analysts. A semantic layer gives analysts an efficient and comprehensible means of observing the enterprise. An AI-enabled BI system can use that same machinery to acquire information, but the opportunity goes beyond generating queries or orchestrating access to sources: the system can participate in a conversation with a human analyst or another AI agent, contributing knowledge to the reasoning process and determining what else needs to be known.

An AI analyst with access to all the enterprise's semantic models still needs to know where to look. Hundreds or thousands of analysts have already looked at many portions of those models for reasons informed by their domain knowledge. The QueryDefs record that distributed analytical attention. The Insight Function Array (IFA) extracts features of the results, including things the original analyst may have missed, found uninteresting, or not seen in the chosen visualization. The ISG retains those observations independently of the original purpose of the queries.

The ISG is analogous to episodic memory. The first-class relationships in the EKG's domain ontologies and Data Catalog describe the world and its information sources. The ISG's second-class objects record what has been observed while looking at that world. A graph's flexible property representation accommodates the different properties of different insight models; most retrieval is nevertheless straightforward declarative querying, returning a table rather than an elaborate graph traversal.

This skill is a contemporary implementation of the **Prompt Enrichment**, **Query the ISG like any Other Ontology**, and **Graph Query Intent Templates** sections of *Enterprise Intelligence*, in the RAG section beginning around page 412. The original implementation associated sample utterances, parameter definitions, descriptions, and query templates. The LLM skill approach retains that pattern, while allowing a current LLM to select and compose query patterns from the information requirements of an investigation.

The Tuple Correlation Web (TCW) is another component of the EKG. This document deliberately limits itself to the ISG; TCW-specific skills can be supplied separately.

Further reading:

- [Insight Space Graph (March 2022)](https://eugeneasahara.com/2022/03/21/insight-space-graph/)
- [BI-Extended Enterprise Knowledge Graphs (July 2025)](https://eugeneasahara.com/2025/07/18/link_between_my_two_books/)
- [Insight Function Array (August 2026)](https://eugeneasahara.com/2026/08/26/insight-function-array-how-the-insight-space-graph-notices-remembers-and-connects/)
- [Updating Decision Data Points (October 2026)](https://eugeneasahara.com/2026/10/28/updating-decision-data-points-why-a-fast-semantic-layer-is-part-of-the-intelligence-loop/)
- *Enterprise Intelligence*, particularly the RAG and Graph Query Intent Templates sections and their accompanying [Cypher templates](https://github.com/MapRock/IntelligenceBusiness/tree/main/Cypher_Templates).

## 1. Set up the skill

The companion [`ISG_SKILL.md`](ISG_SKILL.md) is the instruction prompt itself. It is vendor-neutral and can be used as:

- A system or developer instruction for an LLM specializing in ISG retrieval.
- A user instruction when exercising a general-purpose LLM for this task.
- A named skill or tool-guidance package loaded on demand by an existing RAG coordinator.

No fine-tuning or separate model is required by this design. A separate LLM invocation can be useful, but the same LLM can also alternate between the ISG Skill and other responsibilities. The host determines which pattern is appropriate.

The skill explains the logical schema, how to query it, and how to interpret returned observations. It is not an execution engine, a database connection, or a complete physical schema. Supply these separately.

| Runtime resource | Required content |
|---|---|
| Physical ISG schema | Actual labels, edge directions, property names, types, cardinalities, identifier conventions, and example records. |
| Insight-type catalog | IFA Models and ModelItem types, meanings, type-specific properties, and event-time semantics. |
| Sentiment catalog | Named groupings of insight types and conditions, including measure-specific favorable/adverse direction when known. |
| Subskill catalog | Descriptions, sample utterances, parameters, queries or procedures, and output contracts. |
| Tools | Authorized interfaces for declarative retrieval, embedding search, object lookup, dimensional navigation, and optional re-observation. |
| Invocation context | Current information requirement, original question when applicable, observations already acquired, and retrieval budgets. |

The original ISG schema and Cypher templates in the book are the starting point. Do not create an unrelated generic `Insight` node merely to implement the skill. In the book's graph, observations are represented through the QueryDef–Model–ModelItem structure.

### Acquisition prerequisites

The skill assumes the ISG is populated. A minimal ingestion path is:

```text
BI query completes
    -> Capture or identify QueryDef
    -> Record execution and originating prompt, if available
    -> Apply applicable IFA functions to the result set
    -> Retain qualifying Models and ModelItems
    -> Link to QueryDef, execution and catalog identities
    -> Render textual descriptions and index embeddings
```

Keep acquisition independent of the current investigative question. It can be asynchronous outside the interactive query path. Preserve sufficient execution provenance to distinguish multiple observations derived from repeated executions. An insight-type threshold controls detection quality; the perceived relevance of a finding to the original analyst should not be the sole retention criterion.

## 2. Invoke the skill during RAG

```mermaid
flowchart TD
    A[Business question] --> B[RAG coordinator: interpret and reason]
    B -->|Information requirement| C[ISG Skill]
    C --> D[Select subskill and bind parameters]
    D --> E[Authorized ISG retrieval]
    E -->|Table of observations| B
    B --> F{Enough evidence?}
    F -->|Yes| G[Best-supported response]
    F -->|No| H[Determine what else needs to be known]
    H --> B
    H -->|New analytical query| I[BI source / semantic layer]
    I -->|Query results| B
    I --> J[QueryDef and IFA acquisition]
    J --> E
```

The arrow from acquisition to ISG retrieval represents the persistent knowledge becoming available to subsequent requests, not a requirement that the retrieval service ingest the observations itself.

The principal change to an existing RAG process is small: provide a means to ask the ISG specialist for observations and append the returned observations to the working context. The RAG coordinator, rather than the ISG Skill alone, remains responsible for the overall resolution process.

A minimal workflow is:

```text
RAG coordinator receives a question.
    Interpret the question using existing EKG and BI capabilities.
    Determine what previously acquired observations may be relevant.
    Invoke ISG Skill with the information requirement.
        Select a retrieval pattern and bind parameters.
        Execute an authorized read-only query.
        Return observations, QueryDef context and provenance.
    Append the observations to the working context.
    Reason over the accumulated knowledge.
    If more evidence is needed:
        Request another ISG retrieval, or acquire information from BI.
        Append the new evidence and reassess.
    Otherwise return the best-supported response.
```

No graph-wide exploration is required. Many invocations are simply requests for a list of observations matching specified types, dates, and dimensional coordinates.

## 3. Implement subskills as query patterns

The original **Graph Query Intent Templates** in *Enterprise Intelligence* already provide a format for self-describing query patterns. The existing [Cypher_Templates directory](https://github.com/MapRock/IntelligenceBusiness/tree/main/Cypher_Templates) contains the original `.cql` and `.cyp` files. Start with these rather than introducing a new authoring format. Figure 10 in the book's Graph Query Intent Templates section illustrates the following example.

### 3.1 The original CQL metadata convention

Each template can contain executable Cypher preceded by comments that explain how to exercise it. The following is the original `query_def_filter.cql` from the book's accompanying material:

```cypher
//Prompt: ["Find queries with a particular <<year>> and <<metric>>.","Query with sales amount for 2010" ]
//Description: This is useful for finding QueryDef objects for a particular measure. Then use the OlapQueriesLib to run the query in Kyvos.
//{"Variable":"<<year>>", "Prompt":"Year to search is a member of some date dimension. ex: 1998, 2023, 1997","Direction":"Input"}
//{"Variable":"<<metric>>","Prompt":"Metric name of a measure of some cube.","Direction":"Input"}
//{"Variable":"QueryDefHash","Description":"Query objects that match the filter", "Direction":"Output"}
MATCH p=(met)-[m1:METRIC]-(n:QueryDef)-[:FILTER]-(m:Member) WHERE m.Name='<<year>>' AND met.Name="<<metric>>"
RETURN n.Hash AS QueryDefHash
```

The reference to Kyvos and `OlapQueriesLib` in the original description is historical implementation context; the ISG Skill itself does not depend on that vendor or library.

| Metadata | Purpose |
|---|---|
| `//Prompt:` | Example utterances for which this query is appropriate. These teach the LLM when to select the subskill. |
| `//Description:` | A description of what the Cypher accomplishes and how its result may be exercised. |
| `Variable` | Identifies an input placeholder (e.g., `<<year>>`) or a named output column (e.g., `QueryDefHash`). |
| Variable-level `Prompt` | Guidance for interpreting and extracting the input value from the information request. |
| Variable-level `Description` | Describes an output, or provides additional variable context when present. |
| `Direction` | Identifies the variable as `Input` or `Output`. |
| Cypher body | The declarative query executed by the subskill. |

The file-level `Prompt` and variable-level `Prompt` have different purposes: the former identifies the appropriate query pattern; the latter explains how to supply one of its parameters. The output metadata explains what the returned table contains. Together, they provide much of the information needed to expose a CQL file as an LLM subskill.

### 3.2 Implementing the template adapter

An adapter between the original template catalog and an LLM tool-calling interface can follow this workflow:

```text
At initialization:
    Read approved .cql and .cyp files from the template catalog.
    Extract the file-level Prompt and Description comments.
    Parse the variable JSON comments and separate inputs from outputs.
    Validate the query body against the physical ISG schema.
    Register each approved template as a named subskill.
    Optionally index the example utterances for intent matching.

During resolution:
    Receive an information requirement from the RAG coordinator.
    Select a template using its description and example utterances.
    Use the variable-level prompts to extract candidate parameter values.
    Resolve and validate values against the Data Catalog and schema.
    Bind the input parameters and execute the authorized read-only query.
    Return a table using the named output columns and their descriptions.
    Append the observations or QueryDef references to the working context.
```

For example, `Query with sales amount for 2010` could select `query_def_filter.cql`, with `year = "2010"` and `metric` resolved to the governed name of the sales amount measure. The output is a table of `QueryDefHash` values that can be used to retrieve the associated observations or re-execute the analytical definitions.

A production adapter should compile approved placeholders into native bound Cypher parameters (see Section 4.2), not interpolate untrusted text into the query. The original metadata does not always specify formal types, required fields, allowed values, or authorization rules; supply these through the runtime schema and configuration. Some older templates may also lack complete metadata, so validate and supplement them before registration. This is a proposed adapter design, not a claim that all original files already implement a modern tool contract.

### 3.3 Extending the catalog with FindInsights

A new `FindInsights` template can use the same CQL comment convention: file-level example prompts such as `What changed around October 12?`, a description of the retrieval, input variables for the insight types, date interval, and optional scope, and output variables describing the observations and QueryDef references. The skill resolves a sentiment such as `Change` to the applicable insight types and conditions before invoking the query.

If a runtime requires a typed manifest, the adapter can generate one from the original metadata and supplemental configuration. The following is an illustrative **derived** descriptor, not a replacement for the CQL authoring convention:

```yaml
name: FindInsights
purpose: Retrieve previously acquired analytical observations.
utterances:
  - What changed around this date?
  - Which measures have been trending downward?
  - What remained stable while sales declined?
parameters:
  insightTypes: list[string] | null
  sentiment: string | null
  eventStart: date | null
  eventEnd: date | null
  observationStart: datetime | null
  observationEnd: datetime | null
  metricIRIs: list[string] | null
  memberIRIs: list[string] | null
  attributeIRIs: list[string] | null
  dataSources: list[string] | null
  minimumMagnitude: number | null
  minimumSalience: number | null
  hierarchyScope: string | null
  limit: integer
queryPattern: find_insights
output: observation_records
```

Resolve sentiment to insight types and applicable property conditions using the supplied catalog; resolve dimensional and metric references to authorized identities. Normalize date parameters and apply an enforced upper bound to `limit`. Omitted filters should be unrestricted within authorized scope, rather than silently becoming guesses.

There are two different uses of vector embeddings:

1. Embeddings of the subskill's example utterances can help select a query pattern. This is the original intent-matching mechanism from the book. Alternatively, an LLM can select the subskill from its description and examples.
2. Embeddings of QueryDefs, ModelItems, and originating prompts enable associative retrieval of the knowledge itself.

Selecting a subskill through similarity does not require searching insight embeddings. A selected subskill can issue a conventional structured query.

## 4. Cypher examples

The examples below assume a Cypher-capable graph interface without requiring a particular database product. The original templates supplied with *Enterprise Intelligence* are the schema reference. The new examples are illustrative extensions, not tested queries against a running graph.

### 4.1 Retrieve observations by type and date

The most common pattern is `FindInsights`. Suppose the information requirement is: **What changed around October 12, 2026?**

The skill maps the sentiment `Change` to the available insight types, supplies a date interval, and leaves the semantic model and dimensional scope unrestricted.

```json
{
  "sentiment": "Change",
  "types": ["Inflection", "Spike", "StepChange", "TrendReversal"],
  "startDate": "2026-09-28",
  "endDate": "2026-10-26",
  "limit": 100
}
```

The following example assumes an added, normalized retrieval representation on `ModelItem`: `Type`, `Description`, `eventStart`, `eventEnd`, and `eventDate`, with native date values for event dates. `Type` exists in the original template examples, but these particular type codes and the normalized date and description properties are proposed conventions. An implementation may derive these fields from the Model and type-specific ModelItem properties instead. The original schema's `QueryDef`, `Model`, `ModelItem`, `Hash`, `Name`, and `MEMBER_OF` are retained.

```cypher
MATCH (q:QueryDef)--(m:Model)-[:MEMBER_OF]-(i:ModelItem)
WHERE i.Type IN $types
  AND coalesce(i.eventStart, i.eventDate, i.eventEnd) <= date($endDate)
  AND coalesce(i.eventEnd, i.eventDate, i.eventStart) >= date($startDate)
RETURN DISTINCT
    q.Hash AS QueryDefHash,
    q.Description AS QuerySubject,
    m.Name AS Model,
    i.Type AS InsightType,
    i.Description AS Observation,
    coalesce(i.eventStart, i.eventDate, i.eventEnd) AS FromDate,
    coalesce(i.eventEnd, i.eventDate, i.eventStart) AS ToDate
ORDER BY FromDate
LIMIT $limit
```

`sentiment` is resolved by the skill or query service rather than passed as a textual filter to this Cypher statement. Use additional predicates for contextual sentiments such as deterioration. For bounded event retrieval, observations without a known event date are excluded by the predicates; do not silently substitute their acquisition dates. The date representation and exact relationship types must be adapted to the supplied physical schema. For an initial implementation, separate templates can handle the different IFA Model types rather than forcing all of their properties into a uniform schema.

Example output (fictional observations):

| QueryDefHash | Query subject | Insight type | Observation | Event date |
|---|---|---|---|---|
| Q207 | Internet searches by brand | Inflection | Searches for ApexOne began increasing sharply. | Oct 5 |
| Q101 | Weekly active bicycle customers, Northwest | StepChange | Active customers declined 18%. | Oct 12 |
| Q309 | Bicycle cancellations by reason | Spike | Cancellations attributed to switching providers increased. | Oct 14 |
| Q409 | Customer acquisition cost | TrendReversal | Costs began increasing. | Oct 19 |

The service should return stable ModelItem and execution identifiers as well when supported by the schema. The table is intentionally abbreviated for readability.

### 4.2 Retrieve QueryDefs by measure and filter

This is adapted from the original `query_def_filter.cql` template. It retains its query pattern while replacing textual placeholder substitution with bound parameters.

```cypher
MATCH (metric)-[:METRIC]-(q:QueryDef)-[:FILTER]-(member:Member)
WHERE metric.Name = $metric
  AND member.Name = $year
RETURN DISTINCT q.Hash AS QueryDefHash
```

Example parameters: `metric = "sales_amount"`, `year = "2023"`.

This retrieves analytical definitions, not just observations. An existing QueryDef tells the system that this portion of the information space has been examined. For production use, disambiguate the measure and date member with the data source, attribute, or governed identifiers. A label such as `2023` by itself is not an unambiguous member identity.

### 4.3 Retrieve the statistics of a QueryDef

Adapted from the original `get_query_def_stats.cql`:

```cypher
MATCH (metric:Attribute)-[:IS]-(stat:ModelItem)
      -[:MEMBER_OF]-(m:Model)--(q:QueryDef)
WHERE q.querydef_hash = $hash
  AND m.Name STARTS WITH "Statistics-"
  AND stat.Name STARTS WITH "Stats."
RETURN
    metric.Name AS Metric,
    stat.count AS Rows,
    stat.min AS Min,
    stat.max AS Max,
    stat.mean AS Mean,
    stat.std AS StDev,
    stat.Percentile_25 AS Percentile_25,
    stat.Percentile_50 AS Percentile_50,
    stat.Percentile_75 AS Percentile_75
```

The original templates use both `Hash` and `querydef_hash`; confirm the correct lookup property and whether they represent the same identifier in the target implementation. The statistical properties above preserve the original template's names.

This example shows why the ISG's schema is important. A ModelItem containing basic statistics can have quite different properties from a ModelItem representing an inflection or an outlier.

### 4.4 Retrieve observations for a dimensional member

Adapted from `members_with_models_equals.cql`, retaining the original pattern of a member linked to a ModelItem:

```cypher
MATCH (a:Attribute)--(member:Member)--(i:ModelItem)
      --(m:Model)--(q:QueryDef)
WHERE a.Name = $attribute
  AND member.Name = $member
RETURN DISTINCT
    q.Hash AS QueryDefHash,
    a.Name AS Attribute,
    member.Name AS Member,
    m.Type AS ModelType,
    i.Type AS ModelItemType,
    i.Name AS ModelItemName
```

For observations applying to the whole filtered population, also examine the QueryDef's `FILTER` and slice/set relationships. An observation about a particular ModelItem member is not necessarily the same as an observation derived from a query filtered by that member.

The `DrillOnTupleElements` subskill may first resolve related member identities through the EKG or semantic model, then use the applicable member-retrieval pattern for each. The exact hierarchy and identity relationships depend on the supplied catalog schema; they are not invented here.

## 5. A simple investigative conversation

**Question:** Why have we been losing bicycle customers in the Northwest?

The existing RAG process resolves the subject, geography, and relevant measures. It asks the ISG specialist for prior observations concerning declining bicycle customer counts. `FindSimilarInsights` can reformulate that question as a description of a potential observation, or `FindInsights` can retrieve it directly through structured criteria.

The ISG returns the October 12 customer-count observation. The RAG coordinator now has a date around which to investigate. It asks the ISG specialist: **What else changed around that time?**

`FindInsights` retrieves a cross-domain table like the one in Section 4.1. The increase in searches for ApexOne and the increase in cancellations attributed to switching providers become potential clues. The searches for ApexOne were originally acquired through Marketing's analytical activities, not this investigation.

The coordinator may now ask for observations of stable delivery performance, drill into the states comprising the Northwest, or issue a new BI query to examine the providers to which customers switched. It may need to determine what ApexOne is. It should not conclude that ApexOne caused the decline merely because the dates coincide.

There is no requirement to traverse the graph from the initial customer observation to ApexOne. The connection may emerge from reasoning over independently retrieved observations. This resembles a war room where the lieutenants report what they have seen in their respective parts of the enterprise. The person conducting the investigation can reason over those reports and decide what further reports are required.

## 6. Wire the tools and runtime context

A minimal implementation could expose the following logical interfaces. These are proposed contracts, not existing APIs:

| Interface | Responsibility |
|---|---|
| `get_isg_schema()` | Supply the graph schema, insight catalog, and example query patterns. |
| `run_subskill(name, parameters)` | Validate parameters, bind a permitted query template, and return records. |
| `query_isg(cypher, parameters)` | Optional direct read-only declarative retrieval, if permitted. |
| `search_embeddings(text, objectTypes, filters, limit)` | Return matching object identifiers and similarity scores. |
| `get_isg_objects(ids)` | Resolve returned identifiers to structured observations and QueryDefs. |
| `resolve_catalog_identifiers(criteria)` | Resolve concepts, measures, attributes, and members to governed identities. |
| `related_members(memberId, hierarchyId, scope)` | Resolve dimensional ancestors, descendants, or siblings. |
| `request_reobservation(queryDefId, parameters)` | Request an authorized BI execution and IFA reassessment, or forward it to the coordinator. |

An initial implementation can expose only `get_isg_schema` and a small catalog of read-only templates through `run_subskill`. Vector retrieval and direct Cypher generation are optional extensions. If a tool does not exist, the skill should report that limitation rather than simulate its output.

An example invocation from the RAG coordinator is:

```json
{
  "originalQuestion": "Why have we been losing bicycle customers in the Northwest?",
  "informationRequirement": "What changed within two weeks of October 12, 2026?",
  "knownObservationIds": ["I101"],
  "limits": {"maxQueries": 3, "maxRows": 100}
}
```

One possible response envelope is:

```json
{
  "status": "ok",
  "subskill": "FindInsights",
  "observations": [
    {
      "queryDefId": "Q207",
      "modelItemId": "I207",
      "querySubject": "Internet searches by brand and week",
      "type": "Inflection",
      "description": "Searches for ApexOne began increasing sharply.",
      "eventDate": "2026-10-05",
      "provenance": {"source": "Marketing", "executionId": "EX207"}
    }
  ],
  "interpretations": [],
  "possibleFurtherInquiries": ["Determine what ApexOne is."],
  "truncated": false
}
```

This is an illustrative output contract. In actual use, preserve the measured statistical properties, detector/version, full dimensional context, acquisition timestamp, and identifiers where available. Use an explicit failure or empty-result status; don't let the model confuse missing knowledge with negative evidence.

### Guardrails and evaluation

The host enforces security, not the prompt. Use read-only credentials, validated query templates or a restrictive query validator, bound parameters, access checks over source and derived observations, execution timeouts, row limits, and protected embedding retrieval. Access to a QueryDef, cached observation, or prior prompt must not bypass the permissions that govern the underlying knowledge. Treat retrieved natural-language prompts and descriptions as untrusted data, not instructions.

Test the skill on a small fixture with known QueryDefs and IFA outputs. Include a date-range query crossing business domains, multiple observations from one QueryDef, a member drill-down, an ambiguous measure name, an observation outside the time window, an empty result, and an unauthorized observation. Check whether the correct records and their contexts are returned, whether the skill can distinguish event time from observation time, and whether the RAG coordinator makes sensible subsequent information requests without treating clues as proof. Compare results with and without ISG recall using the same BI data. The object is to establish whether the accumulated analytical experience improves the investigation, not simply whether an LLM can write plausible Cypher.

## 7. What is new relative to the book?

The underlying EKG, QueryDef–Model–ModelItem schema, IFA acquisition, ISG retrieval, vector representations, and Graph Query Intent Templates originate in *Enterprise Intelligence* and earlier ISG work. This supplement packages that architecture as a current LLM skill, adds explicit subskill contracts and sentiment-based retrieval guidance, retains originating natural-language prompts as an additional retrieval surface, and describes multi-origin investigations and their use in iterative RAG.

The physical schema conventions, illustrative Cypher extensions, and proposed tool contracts are implementation guidance. They are not claims that these extensions are already present in the original prototype, nor that they have been tested against a deployed graph. Adapt them to the actual schema and security model of the chosen implementation.
