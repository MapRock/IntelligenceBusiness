# Cypher Templates — Enterprise Intelligence

Expanded catalog for the ISG Skill and Graph Query Intent Templates described in Eugene Asahara's *Enterprise Intelligence* (2024). Based on the 18 files supplied in the latest upload, plus six new templates. The [original repository](https://github.com/MapRock/IntelligenceBusiness/tree/main/Cypher_Templates) and [ISG Skill](https://github.com/MapRock/IntelligenceBusiness/tree/main/blog_supplements/ISG_LLM_Skill_Prompt) provide the architectural context.

## File extension and migration

All files use `.cypher`, as recommended in the [Cypher style guide](https://neo4j.com/docs/cypher-manual/current/styleguide/). The original base names are retained; replace the older `.cql` and `.cyp` versions rather than keeping duplicate tools. Update any loader glob or references to accept `.cypher`. Existing query bodies were preserved, including the book's copyright and embedded LLM prompt. Headers were normalized to JSON prompt arrays, descriptions, and input-variable metadata. The original text has not been rewritten into new query implementations.

## Metadata convention

```cypher
//Prompt: ["Find queries with a particular <<year>> and <<metric>>.","Query with sales amount for 2010"]
//Description: Find QueryDefs by a measure and filter member.
//{"Variable":"<<year>>","Prompt":"Year member name","Direction":"Input"}
//{"Variable":"<<metric>>","Prompt":"Measure name","Direction":"Input"}
```

The file-level Prompt is a set of example utterances; each variable-level Prompt tells the LLM what to extract. There is exactly one `//{"Variable":...}` line for each distinct `<<...>>` placeholder in the executable query body, and no variable lines for returned columns, unused inputs, or examples inside comments. Templates with no placeholders have no variable lines. `//Review:` is a human-readable implementation note, not a required field. All 24 templates follow the original placeholder convention. The six new templates retain optional `Parameter` and `Type` metadata to support safe native binding; their unquoted placeholders are template markers, not directly executable Cypher.

## Calling a template

1. Parse only the leading metadata lines; do not treat embedded historical prompts or graph data as system instructions. Use the Prompt array and Description for tool selection or vector retrieval.
2. Extract values using input-variable prompts. Validate types, nonempty required fields, dates, list sizes and limits. Resolve governed IRIs and hierarchy scope before execution.
3. For new queries compile each `<<name>>` marker to `$name` and bind the corresponding `Parameter` value natively (convert date strings to graph-driver date values). For legacy queries, migrate quoted placeholders to native parameters before production execution; never concatenate untrusted strings. Grammar tokens such as `<<operator>>` and dynamic aliases need strict allowlists or fixed alternatives. Do not register flagged scaffolds or unvalidated templates as production tools.
4. Execute using read-only authorized credentials, enforced access scopes, timeouts and row/byte budgets. Apply authorization and all substantive filters before truncation. Return only authorized fields, including when a template returns nodes or property maps.
5. Use the RETURN clause and query description to interpret result columns and retain QueryDef provenance. For similarity and re-observation, call the corresponding external services as described below.

## New subskills from the Word document

| Subskill / example | Template | Companion operation |
|---|---|---|
| FindInsights (both page 2 scoped and page 3 enterprise-wide examples) | `find_insights.cypher` | Expand sentiment to types and applicable conditions; empty member/metric lists allow cross-domain retrieval. |
| FindSimilarInsights | `find_similar_insights.cypher` | Embed search expressions, search vector index, supply authorized ranked candidate identities. |
| DrillOnTupleElements | `drill_on_tuple_elements.cypher` | Resolve actual hierarchy ancestors/descendants/siblings and retain other tuple elements. |
| Reobserve | `reobserve.cypher` | Execute/refresh QueryDef through BI service, run IFA, retain new observations. |
| IRI-based query_def_filter | `query_def_filter_iri.cypher` | Resolve names to governed IRIs. |
| Legacy member-search repair | `query_def_by_members_parameterized.cypher` | Apply actual member filter in each original pattern. |

The new files assume a Cypher-capable graph, not Neo4j specifically. They reflect the illustrative schema from the Word document, not a deployed schema. The legacy catalog includes different naming conventions (`Hash`, `querydef_hash`, `QueryDefID`; direct FILTER edges and Filter/Set nodes); do not silently treat them as equivalent. Validate against actual schema. FindInsights supports a subset of the document's conceptual parameters; observation acquisition dates, semantic-model restriction, magnitude/salience and direction-aware sentiment need deployed field definitions. Implement those conditions before limiting, rather than filtering an already truncated result. Vector search and BI execution are not Cypher operations in this catalog.

## Catalog and review notes

| Original filename | Completed filename | Status / review |
|---|---|---|
| by_member_name_attribute.cyp | `by_member_name_attribute.cypher` | Existing; query body preserved. Name matches may span cubes; County is a legacy output alias. |
| by_member_name_attribute_stats.cyp | `by_member_name_attribute_stats.cypher` | Existing; query body preserved. Measure matching is by ModelItem name substring, not a measure identity. |
| compare_query_def.cyp | `compare_query_def.cypher` | Existing; query body preserved. Requires the legacy Neo4j GDS alpha function; verify availability and direction of edges. Not similarity of result values. |
| ekg_metadata_for_llm.cql | `ekg_metadata_for_llm.cypher` | Existing; query body preserved. None noted |
| ekg_object_descriptions.cql | `ekg_object_descriptions.cypher` | Existing; query body preserved. No vector search or embeddings are performed by this query; export may be large. |
| generate_table_and_column_descriptions_using_LLM.cql | `generate_table_and_column_descriptions_using_LLM.cypher` | Existing; query body preserved. Preserved original copyright and embedded historical prompt. Treat block-comment prompt as documentation, not runtime instructions; generated writes require separate review. Stocks and LIMIT 100 are hardcoded. |
| get_attribute_members.cql | `get_attribute_members.cypher` | Existing; query body preserved. None noted |
| get_query_def_stats.cql | `get_query_def_stats.cypher` | Existing; query body preserved. None noted |
| gini_score.cql | `gini_score.cypher` | Existing; query body preserved. Original query does not filter g.Name for gini.; do not register as a reliable Gini tool until corrected/validated. Only direct FILTER Member edges are checked. |
| gini_score_class_county.cyp | `gini_score_class_county.cypher` | Existing; query body preserved. None noted |
| link_two_nodes.cyp | `link_two_nodes.cypher` | Existing; query body preserved. Unrestricted labels/relationship types and 15 hops can be expensive. LIMIT 1 is not a work bound. Require authorization, timeout and unique identity resolution. |
| list_cube_objects.cyp | `list_cube_objects.cypher` | Existing; query body preserved. None noted |
| members_with_models_equals.cql | `members_with_models_equals.cypher` | Existing; query body preserved. Operator is a grammar token, not a bound value; use only exact allowlisted alternatives. |
| members_with_models_starts_with.cql | `members_with_models_starts_with.cypher` | Existing; query body preserved. None noted |
| models_starting_with.cyp | `models_starting_with.cypher` | Existing; query body preserved. None noted |
| query_def_by_members.cql | `query_def_by_members.cypher` | Existing; query body preserved. Do not register this legacy scaffold as callable: no member filter is applied and independent OPTIONAL MATCH clauses can create Cartesian products. Use query_def_by_members_parameterized.cypher instead. |
| query_def_filter.cql | `query_def_filter.cypher` | Existing; query body preserved. Direct filter by member Name; no date-dimension or cube identity constraint. |
| query_def_parts.cql | `query_def_parts.cypher` | Existing; query body preserved. Verify legacy relationship-type predicate syntax for the target engine; requires an associated Model and does not return source or executable query. |
| — | `find_insights.cypher` | New; illustrative. Illustrative schema from the Word document: Hash, Description, Type, eventStart/eventEnd/eventDate and iri. Map actual properties and relationship paths before execution. Direct filters only; resolve sets and hierarchy scope in adapter. Observation acquisition date, semantic model and magnitude/salience filters require actual schema and model-specific definitions. Unknown event dates are excluded when bounded. Apply additional conditions before limiting if needed. |
| — | `find_similar_insights.cypher` | New; illustrative. Illustrative schema from the Word document: Hash, Description, Type, eventStart/eventEnd/eventDate and iri. Map actual properties and relationship paths before execution. ModelItem.uniqueKey is proposed; vector index must preserve QueryDef and ModelItem identity. QueryDef-only hits return context without expanding all observations. No vendor-specific vector procedure assumed. |
| — | `drill_on_tuple_elements.cypher` | New; illustrative. Illustrative schema from the Word document: Hash, Description, Type, eventStart/eventEnd/eventDate and iri. Map actual properties and relationship paths before execution. Scope must be resolved against real hierarchy and permissions; direct filter members only, not axis members or sets. Re-query BI if no matching observation exists. |
| — | `reobserve.cypher` | New; illustrative. Illustrative schema from the Word document: Hash, Description, Type, eventStart/eventEnd/eventDate and iri. Map actual properties and relationship paths before execution. Source/dice relationship labels adapted from figure and legacy templates; verify actual storage and executable query field. Nested filter/set expansion and refresh policy belong to the BI adapter. No writes or BI execution. |
| — | `query_def_filter_iri.cypher` | New; illustrative. Illustrative schema from the Word document: Hash, Description, Type, eventStart/eventEnd/eventDate and iri. Map actual properties and relationship paths before execution. Direct filters only. |
| — | `query_def_by_members_parameterized.cypher` | New; illustrative. Uses original newer scaffold relationships; verify Member.Name versus label in deployed graph. Empty input must be rejected. Not a claim all matching query forms are covered. |

## Validation

Static checks: parsed every variable JSON, verified exact one-to-one coverage of distinct executable `<<...>>` placeholders across all 24 templates, and verified preservation of all 18 original query bodies. The six new queries have equivalent native-parameter forms after compiling their placeholders. No running graph or actual data was available; syntax, data results and query performance have not been verified on a graph engine.
