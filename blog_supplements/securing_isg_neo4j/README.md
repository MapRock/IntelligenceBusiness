# Securing the Insight Space Graph

*An addendum to Enterprise Intelligence*


In my 2024 book, *Enterprise Intelligence*, I describe the Insight Space Graph (ISG), which retains observations extracted from BI query results by the [Insight Function Array (IFA)](https://eugeneasahara.com/2026/08/26/insight-function-array-how-the-insight-space-graph-notices-remembers-and-connects/), along with the context of those observations. The Tuple Correlation Web (TCW) represents empirically observed relationships among enterprise data points. Both require security that extends to the knowledge derived from the underlying data.

This document is an addendum to the Security section of *Enterprise Intelligence* (page 468). Recent discussions with my colleagues at [Kyvos](https://www.kyvosinsights.com/) prompted me to harden and post this subject. Kyvos is the high-performance semantic layer I recommend in the book as a foundation for AI in BI; it is the example semantic layer throughout this document.

Neo4j's newer security features, reusable SecurityScope nodes, and secured [ISG skills](https://github.com/MapRock/IntelligenceBusiness/tree/main/blog_supplements/ISG_LLM_Skill_Prompt) suggest an approach to implementing the ISG without replicating the entire security engine of the semantic layer. The architecture described here is a proposal, not a description of existing or planned Kyvos product functionality.

## The problem with securing insights

The semantic layer should be the authoritative source for data security. In the Kyvos example, the user's attribute, member, and cell security restrictions govern the data returned by a query. A QueryDef provides the dataframe context for an IFA model: datasource, Filter, Select, and Measures. But the user who executed the query is also part of that context. Different effective permissions can produce different dataframes from the same query.

![A QueryDef connected to an InflectionPoints Model and Date Member nodes](./isg-querydef-inflection-points.png)


*Figure 1. From Enterprise Intelligence: a QueryDef and an InflectionPoints Model whose results are represented by Date Member nodes.Page 363 in Enterprise Intelligence*.

For example, replace the stock filter in Figure 1 with Boston. Someone without access to Boston shouldn't discover these inflection points from a Date Member node. Securing just the QueryDef leaves other paths to the Model.

The Date Members might participate in thousands of other models. What needs to be secured is the knowledge expressed by the InflectionPoints Model and its relationships to those dates.

## Deriving security dependencies from a QueryDef

Figure 2 is an example from the book of a QueryDef derived from a SQL query. The QueryDef is linked to Filter, Column, and Model nodes. The Select (DICED_BY) and Measures (MEASURE_OF) relationships identify columns; Filter components can also identify specific members or ranges. 

![A sales QueryDef linked to a date range, marital status member, sales territory column, and SalesAmount measure](./isg-querydef-sales-filters.png)

*Figure 2. A SalesAmount query by SalesTerritoryKey, filtered by date range and MaritalStatus = M. Page 387 in Enterprise Intelligence.*

| QueryDef element | Security dependency represented |
| --- | --- |
| Datasource | FactInternetSales and DimCustomer, qualified by their semantic model. |
| Filter | OrderDateKey, the date-range predicate, MaritalStatus, and its member M. |
| Select | SalesTerritoryKey, plus the actual population of territories represented in the secured result. |
| Measures | SalesAmount and any underlying secured measure or column dependencies. |
| Effective security | Any implicit filters, masking, or cell restrictions that Kyvos applied for the originating user. |

For simple security rules we can collect model-qualified identifiers from the Column or Member nodes participating in Filter, Select, and Measures. Their own security properties remain independent of a particular query. For example, the MaritalStatus member M and the MaritalStatus column are different dependencies.

During ingestion, we would combine the dependency arrays from those components, remove duplicates, and include the implicit security requirements of the query execution. This becomes the security dependency specification of the QueryDef execution, which the Models and ModelItems can inherit. We don't want to infer the execution's security by examining its visible graph nodes after the fact.

## Representing filters and their security requirements

![QueryDef filter structures: comparison, IN, range, and multidimensional tuple](./isg-querydef-filter-structures.png)

*Figure 3. QueryDef filter structures in the book: comparison, range, IN, and multidimensional tuple filters. Page 389 in Enterprise Intelligene*

Figure 3 illustrates why the security dependencies can't always be represented solely as independent member identifiers. We need to retain the meaning of the filter.

| Filter structure | Security consideration |
| --- | --- |
| Comparison | For City = Boston, Boston is an explicit member dependency. The City attribute and semantic model can have separate permissions. |
| IN | For City IN (Boston, Seattle), both members and the relevant query scope are dependencies. |
| Range | A date range includes the data between its endpoints. Authorization cannot be established just by being able to see the two endpoint members. |
| Tuple | Access to Boston and Sales independently may not imply access to a particular combination of city, product, measure, and time. |

For straightforward permissions use member and column identifiers. For a range, tuple, or more complicated predicate, retain its semantics or a reference to the original effective security context. We don't need to enumerate every contributing cell.

A trend may depend on all observations in its period. An outlier or ranking can depend on a whole population, even if the insight mentions only one member. Initially we may secure some results using the whole originating scope instead of a minimal footprint.

## Inheriting security through Models and ModelItems

![A time-series QueryDef connected to statistical, inflection point, and dominant frequency Models and ModelItems](./isg-querydef-multiple-models.png)

*Figure 4. A single time-series QueryDef with Statistics, InflectionPoints, and Dominant Frequency models. The original figure’s ticker annotation and member label differ; the model structure is what is relevant here. Page 366 in Enterprise Intelligence.*

Figure 4 shows several Models of one QueryDef. The Dominant Frequency Model includes ModelItems, and the Close Column leads directly to those items without passing through the QueryDef.

Security inheritance begins at the QueryDef execution. The effective permissions describe the dataframe Kyvos actually returned.

| Node | Initial security requirements |
| --- | --- |
| QueryDef execution | Explicit query dependencies and effective security of the actual result. |
| Model | Inherit the originating execution’s security requirements. |
| ModelItem | Inherit the parent Model’s requirements plus any additional evidence. |
| Shared Column or Member | Retain its independent security permissions. |

We could later narrow an insight’s scope if its precise evidence is known. Initially, I'd rather hide a little more of the ISG than release something we shouldn't.

When the same QueryDef is reused, associate Models with a particular execution or equivalent secured result.

## Native property-based security in Neo4j

As of Neo4j 2026.08 (Cypher 25, on supported editions), property-based privileges can test whether a value occurs in an array property. [Neo4j’s property-based access control documentation](https://neo4j.com/docs/operations-manual/current/authentication-authorization/property-based-access-control/) describes the privilege syntax and performance considerations.

For example, we could denormalize the security dependencies as a list on the QueryDef execution, Model and ModelItems, using a common Secured label.

```cypher
DENY TRAVERSE ON GRAPH isg
FOR (n:Secured)
WHERE '[City].[Boston]' IN n.securityDependencies
TO RestrictedGroup
```

Define the privilege once per member and role; it applies to all matching nodes, present and future. A Model added later that inherits Boston in its securityDependencies array is also hidden. Use stable, model-qualified identifiers rather than names. Neo4j doesn't automatically inherit permissions through relationships, so we have to populate the dependency property.

### The scalability concern

An array of 20 eight-byte identifiers on each of 10 million nodes amounts to 1.6 GB of raw identifier data before storage overhead. The bigger concern is the cost of evaluating property-based privileges during graph traversal. Neo4j documents that complex TRAVERSE rules can impose significant overhead.

### Normalize the security dependencies

Rather than duplicate large arrays on all the Models and ModelItems, we could define a reusable SecurityScope for each distinct set of security dependencies and effective execution-security requirements. Assign it an identifier referenced by the QueryDef execution and its derived objects.

| Node | securityScopeId | Security dependencies |
| --- | --- | --- |
| SecurityScope | S123 | Boston, DateID, Sales, effective execution scope |
| QueryDef execution | S123 | Reference to scope S123 |
| InflectionPoints Model | S123 | Reference to scope S123 |
| ModelItem / another Model | S123 | Same scope if the dependencies are equivalent |

Many models can thus reference a single scope. Multiple QueryDefs can share it if their security requirements are genuinely equivalent. A scope represents the requirements for accessing the insight, not the permissions of a particular user.

## A hybrid implementation

I'd support both approaches. Use small arrays for simple security where the mapping to Neo4j is faithful and native property checks are efficient. Use SecurityScope for widely shared or more complicated dependencies. The scope approach is particularly attractive when a QueryDef generates many Models and ModelItems.

- **Native Neo4j enforcement.** For simple member and attribute security, evaluate the dependency array on the node itself. Translate Kyvos permissions to Neo4j only where the permission semantics can be preserved.

- **Scope-based enforcement.** Create the scope once from a canonicalized dependency specification, then attach its ID to newly generated Models or ModelItems. Cache authorization by scope, current user/security context and policy version. A new insight reuses the scope without duplicating the array.

- **Native scope grants.** Neo4j 2026.10 supports matching a scalar property to native user tags. We could investigate provisioning authorized scope identifiers as string tags, using an appropriately configured ABAC authorization provider and a grant pattern without broader grants to those nodes.

```cypher
GRANT MATCH {*} ON GRAPH isg
FOR (n:ScopeSecured)
WHERE n.securityScopeId IN abac.native.user_tags()
TO cubeUsers
```

We would need to establish which scopes a user may see before provisioning those tags. It's another option, not an assumption that Neo4j understands the security semantics of Kyvos or another semantic layer.

- **Cell and aggregate security.** Where we cannot establish compatible Kyvos access to the original evidence, suppress the insight or regenerate it in the requesting user's security context. It may initially be necessary to hide more than strictly required.

- **DoNotLoad.** As described in the book, flag particularly difficult or sensitive data so insights dependent upon it aren't loaded at all.

### A note about security scope identity

A scope ID should be assigned from the entire canonicalized security specification, including the model-qualified dependencies, range and tuple predicates, and any implicit execution-security requirements. If the specification changes, create a new scope. The identifier alone isn't proof that a user is authorized, and any cached decision needs to reflect current permissions.

A user gaining or losing access to Boston would affect the applicable privileges or scope authorization. We would not have to rewrite all the Models that happen to depend upon Boston.

## Access through the ISG skills

I would limit access to the ISG to the skills. The skills execute approved graph query patterns under the authenticated user's Neo4j security context and handle the residual authorization that Neo4j cannot enforce natively. We wouldn't depend on the LLM to construct the security predicates.

For example, if a Model carries a SecurityScope ID, the skill can establish the scopes available to the user and use those identifiers in a parameterized query. This is illustrative of the scope check, not an unrestricted Cypher function exposed to the LLM:

```cypher
MATCH (m:Model)
WHERE m.securityScopeId IN $authorizedScopeIds
RETURN m.id, m.description
```

The authorizedScopeIds parameter is determined by trusted code, not by the LLM or the requesting user. The same constraint must apply when arriving at the Model through other paths, including from a Date Member or through the TCW. If an insight is derived from multiple QueryDefs or other sources, the new scope must account for all of the required evidence.

We could also force the query to traverse to a secured QueryDef execution or SecurityScope node as an additional security join. Without the explicit scope check, simply having a relationship to a secured node doesn't automatically hide the Model.

The security requirements also extend to embeddings, correlations, counts, and vector-search results. The LLM serving an end user should receive only observations authorized for that user; the absence of an accessible observation is not evidence that it doesn't exist.

Invalidate authorization decisions when Kyvos permissions change. Security properties must be maintained by trusted ingestion code; incomplete or stale security mappings must fail closed. A property-based DENY alone does not guarantee this if a required property is missing.

Models and ModelItems needn't originate from semantic layer queries. Independently created associations, sequences, and causal relationships can inherit security from their respective sources.

## Enterprise-wide analysis and super access

There should also be an enterprise-wide analytical security context with super access to the ISG. For example, the ISG tells us what happened, and the TCW is more about modeling what we're experiencing, including relationships that might suggest cause and effect. We don't want the enterprise's ability to discover those relationships to be limited to the perspective of a particular user.

I'd use a separate analytical LLM instance, probably a private LLM, with skills operating under an explicitly authorized service identity. That identity could read the entire permitted enterprise ISG (not other tenants or excluded data) without being a database administrator. In Neo4j we'd provision a separate role without conflicting denies, not simply add a broad GRANT to a restricted user. See [Neo4j's role-based access control](https://neo4j.com/docs/operations-manual/current/authentication-authorization/manage-privileges/).

The result of that analysis is also secured. For example, a TCW relationship discovered using Boston and Seattle observations inherits the requirements of both. We can store the relationship with a SecurityScope accounting for its evidence. Someone without access to Boston should not receive that relationship unless a separately authorized derivation establishes that it is safe to disclose.

I would isolate this instance from end-user conversations, constrain its tools and protect its prompts, logs and outputs. Private deployment alone is not the security boundary. Publication into the ISG and subsequent retrieval must be enforced by trusted code, not by asking the LLM to redact its answers. This is consistent with [OWASP's guidance on excessive agency](https://genai.owasp.org/llm2026/llm032026-excessive-agency/).

## What I would test first

- **Correctness.** Execute the same QueryDef under different permissions. Verify Model sharing or suppression, alternate access paths, and independent visibility of authorized Date or Column nodes.

- **Complex scopes.** Exercise member, attribute, cell, and aggregate restrictions, changed permissions, vector-search and TCW paths.

- **Super access.** Verify full-scope discovery and secure publication, and that a restricted user cannot invoke the privileged identity or obtain its restricted results indirectly.

- **Scalability.** Measure distinct scope cardinality, storage, ingestion cost, authorization caching and retrieval latency for representative Kyvos workloads. Compare native array rules with shared SecurityScope enforcement.

I haven't benchmarked either approach yet, but I think the hybrid is a reasonable starting point.
