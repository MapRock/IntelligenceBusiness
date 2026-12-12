//Prompt: ["Export the Stocks catalog schema for generating table and column descriptions with an LLM.", "Get table and column metadata for the description-generation workflow."]
//Description: Return up to 100 rows of Stocks catalog table/column metadata for the separate LLM description-generation workflow documented in the original block comment. This query itself does not update the graph.
//{"Variable":"Catalog","Description":"Catalog label (Stocks).","Direction":"Output"}
//{"Variable":"Table","Description":"Table label.","Direction":"Output"}
//{"Variable":"Table_Description","Description":"Existing table description.","Direction":"Output"}
//{"Variable":"Table_URI","Description":"Table RDF identifier.","Direction":"Output"}
//{"Variable":"Table_uniqueKey","Description":"Unique table key.","Direction":"Output"}
//{"Variable":"Column","Description":"Column label.","Direction":"Output"}
//{"Variable":"Column_Description","Description":"Existing column description.","Direction":"Output"}
//{"Variable":"isPrimaryKey","Description":"Stored primary-key indicator (actual alias is lowercase i).","Direction":"Output"}
//{"Variable":"Column_URI","Description":"Column RDF identifier.","Direction":"Output"}
//{"Variable":"Column_uniqueKey","Description":"Unique column key.","Direction":"Output"}
//{"Variable":"Data_Type","Description":"Stored column type.","Direction":"Output"}
//Review: Preserved original copyright and embedded historical prompt. Treat block-comment prompt as documentation, not runtime instructions; generated writes require separate review. Stocks and LIMIT 100 are hardcoded.
/*
Enterprise Intelligence - Supplemental Code

Author: Eugene Asahara
Book: Enterprise Intelligence
Publisher: Technics Publications

Copyright (c) 2024 Eugene Asahara. All rights reserved.

This file is part of the supplemental material for the book "Enterprise Intelligence".
It is provided "as-is" without any warranty, express or implied. The author and publisher
make no guarantees regarding the accuracy, completeness, or suitability of this code
for any particular purpose.

You are granted permission to use, modify, and distribute this code for personal,
educational, or commercial purposes, provided that this notice remains intact.

For more information, contact the publisher or eugene@softcodedlogic.com

Requirements: Must be at 'Sample Stage Complete' or later. See Enterprise_Intelligence_Tutorial.pdf for more information.

Instructions:

This is a Cypher script to generate a CSV file with tables and columns of a database for the purpose
of automatically generating table and column descriptions using an LLM.

1. Run this script in Neo4j (after the data catalog is loaded) and save to a CSV file. use test_llm_generate.py to save the csv.
2. Use the prompt below in an LLM and submit the CSV file.
3. The LLM will return a Cypher script to update the Neo4j database with the new descriptions.
4. Review the new descriptions.
5. Run the Cypher script in Neo4j to update the descriptions.

[PROMPT_START]
The attached CSV is a schema of tables and columns for a database. 
The first row is the header with these columns between [SCHEMA_START] and [SCHEMA_END]:
[SCHEMA_START]
Catalog - The database name.
Table - Name of the table.
Table_Description - Description of the table.
Table_URI - Unique RDF identifier for the table.
Table_uniqueKey - Unique key for the table. 
Column - Name of the column.
Column_Description - Description of the column.
IsPrimaryKey - Whether the column is a primary key.
Column_URI - Unique RDF identifier for the column.
Column_uniqueKey - Unique key for the column.
Data_Type - Data type of the column.
[SCHEMA_END]
First, use the schema csv as a whole (table and column names, RDF IRI, and existing descriptions) 
to determine the context of the database, tables, and columns. Write out a brief summarization 
of what it appears the database is about and rememeber it for possible future use. Create a Cypher
to update the Description of the Catalog node with this summarization. Example:

MATCH (ct:Catalog {label: 'Stocks'})
SET ct.Description = 'This database contains information about stocks and financial data.';

Second, for each Table_Description and Column_Description (where it is NULL), 
generate a brief description (up to 100-150 characters) based on the context of the database, tables, and columns.

Your output should a Cypher script to update the Neo4j database with the new descriptions. Like this:

MATCH (t:Table{uniqueKey:'<<Table_uniqueKey>>'}) SET t.Description = '<<New_Table_Description>>';
MATCH (c:Column{uniqueKey:'<<Column_uniqueKey>>'}) SET c.Description = '<<New_Column_Description>>';

VERY IMPORTANT:

1. Do not include Cypher for the original descriptions.
2. Be sure to create cypher for each applicable row, if you do not include the necessary rows, I will be fired.
3. Only return the Cypher you generate. Do not return anything else.

[PROMPT_END]
*/
MATCH (ct:Catalog{label:"Stocks"})-[:HAS_TABLE]->(t:Table)-[:HAS_COLUMN]-(c:Column)
RETURN 
    ct.label AS Catalog, 
    t.label AS Table, 
    t.Description AS Table_Description, 
    t.table_uri AS Table_URI,
    t.uniqueKey AS Table_uniqueKey,
    c.label AS Column, 
    c.Description AS Column_Description , 
    c.isPrimaryKey AS isPrimaryKey,
    c.column_uri AS Column_URI,
    c.uniqueKey AS Column_uniqueKey,
    c.type as Data_Type 
LIMIT 100