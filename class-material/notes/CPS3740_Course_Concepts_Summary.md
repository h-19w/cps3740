# CPS3740 — Database Management Systems
## Summary of all concepts in the course slides

Source: all lecture PPT/PPTX files in this folder (ch1–ch6, Ch04 ER Modeling, L19–L29, Relational Algebra, Triggers).
Textbook: Coronel & Morris, *Database Systems: Design, Implementation, and Management*, 9th ed.

---

## 1. Database Systems (Chapter 1)

**Data and information**
- **Data** = raw facts. **Information** = data processed to show meaning. Information needs context.
- Accurate, relevant and timely information supports good decisions.
- **Metadata** = data about data (size, author, date, description, keywords).

**Database and DBMS**
- **Database** = shared, integrated structure that stores end-user data and metadata.
- **DBMS** = software that manages the structure of the database and controls access to it. It sits between users and data.
- Advantages of a DBMS: data sharing, security, integration, less inconsistency, better access, better decisions, more productivity.

**Types of databases**
- By users: single-user / desktop vs multiuser (workgroup, enterprise).
- By location: centralized vs distributed.
- By use: operational (transactional, day-to-day) vs data warehouse (analysis, decisions).
- By data type: structured, semi-structured, unstructured.

**Database design**
- A good design makes data easy to manage and gives correct information. A bad design causes errors that are hard to find.

**File systems and their problems**
- File systems came before databases: each file had its own program.
- Limits: much programming needed, no ad hoc queries, hard to change structure, complex administration, weak security, **data redundancy**, **data inconsistency**.
- **Structural dependence**: a change in file structure breaks the programs. **Data dependence**: a change in storage breaks data access. Databases give structural and data independence.
- **Data anomalies**: update anomaly, insertion anomaly, deletion anomaly — all come from redundancy.

**Database system environment**
- Parts: hardware, software (OS, DBMS, applications), data, people (admin, designer, analyst, end user), procedures.

**DBMS functions (9)**
1. Data dictionary management (metadata, data abstraction)
2. Data storage management (performance tuning)
3. Data transformation and presentation
4. Security management
5. Multiuser access control (concurrency)
6. Backup and recovery
7. Data integrity management
8. Access languages and APIs (SQL is nonprocedural)
9. Communication interfaces

---

## 2. Data Models (Chapter 2)

**What a data model is**
- A data model is a simplified, abstract view of real-world data. It has data, relationships, constraints and operations.

**Building blocks**
- **Entity**: a thing about which data is kept (becomes a table).
- **Attribute**: a characteristic of an entity (becomes a column).
- **Relationship**: an association between entities.
- **Constraint**: a restriction on the data.

**Degrees of abstraction (ANSI/SPARC levels)**
- **External model** — user views.
- **Conceptual model** — the whole database, software/hardware independent (E-R model).
- **Internal model** — physical storage.
- **Physical model** — how data is stored on disk.

**Business rules**
- Rules that describe the organisation: policies, procedures, principles.
- They are the source of data constraints. They must be documented and shared.

**Types of data models**
- Hierarchical (tree, one parent).
- Network (many parents).
- Relational (tables, rows, columns — the main model of this course).
- Object-oriented / object-relational.
- Entity-relationship model (design tool, not an implementation model).

---

## 3. The Relational Database Model (Chapter 3)

**Tables (relations)**
- A **relation** is a table of rows and columns. Row = **tuple** = entity instance. Column = **attribute**.
- A relational DBMS shows data as tables. A relation has no duplicate rows and no ordered rows.

**Keys**
- **Superkey**: any set of attributes that identifies a row uniquely.
- **Candidate key**: a minimal superkey.
- **Primary key (PK)**: the chosen candidate key. It must be unique and not null.
- **Foreign key (FK)**: an attribute in one table that refers to the PK of another table. It creates the relationship.
- **Composite key**: a PK made of more than one attribute.

**Integrity rules**
- **Entity integrity**: no part of a PK can be null.
- **Referential integrity**: an FK value must match an existing PK value, or be null.

**Dependencies**
- **Functional dependence**: B is functionally dependent on A when each value of A has exactly one value of B.
- **Partial dependence**: dependence on only part of a composite PK.
- **Transitive dependence**: a non-key attribute depends on another non-key attribute.

**Data dictionary and system catalog**
- Metadata store. The catalog holds table names, column names, data types, constraints and indexes.

**Relational algebra (set operators)**
- **Selection (σ)** — choose rows.
- **Projection (π)** — choose columns.
- **Union, Intersection, Difference** — combine tables with the same structure.
- **Product (×)** — all combinations of rows.
- **Join** — combine related rows.
- **Divide** — rows that match all values of another table.

**Codd's rules** — 12 rules that define a truly relational DBMS.

---

## 4. Entity Relationship (ER) Modeling (Chapter 4)

**Entities**
- An **entity** is an object of interest to the end user. It stands for an entity *set*.
- Entity = table; entity instance (occurrence) = row.
- Drawn as a rectangle with a noun in capitals.
- **Strong (regular)** entity vs **weak** entity.

**Attributes**
- **Required** (must have a value) vs **optional**.
- **Domain**: the set of allowed values for an attribute.
- **Identifier (PK)**: attribute(s) that identify each instance uniquely.
- **Composite identifier**: PK of more than one attribute.
- **Simple** vs **composite** attribute (ADDRESS = street, city, state, zip).
- **Single-valued** vs **multivalued** attribute (a person can have many phone numbers).
- **Derived** attribute: computed from other attributes (age from date of birth).

**Multivalued attributes — two ways to implement**
1. Add a new column for each part of the value.
2. Create a new table (usually the better way).

**Relationships**
- **Relationship**: association between entities. **Participant**: an entity in the relationship.
- **Connectivity**: 1:1, 1:M, M:N.
- **Cardinality**: the minimum and maximum number of related occurrences, written (min,max), e.g. (1,1), (0,N).
- **Participation**: mandatory (must have a related instance) vs optional.
- **Degree**: unary (1), binary (2), ternary (3), higher degree.
- **Recursive (unary) relationship**: an entity relates to itself (employee manages employee).

**Existence dependence and strength**
- **Existence-dependent** entity: can exist only with another entity (DEPENDENT exists only with EMPLOYEE).
- **Strong (identifying) relationship**: the child's PK contains a part of the parent's PK.
- **Weak (non-identifying) relationship**: the child's PK does not contain the parent's PK.
- **Weak entity**: (1) existence-dependent and (2) its PK is partly or fully from the parent.

---

## 5. Advanced Data Modeling (Chapter 5)

- **Entity supertype** and **subtype** (generalisation / specialisation). Example: EMPLOYEE → PILOT, ENGINEER.
- **IS-A relationship**: a subtype IS-A supertype.
- **Inheritance**: subtypes share the supertype attributes and add their own.
- **Discriminator**: the attribute that decides the subtype.
- **Subtype existence rules**: mandatory or optional.
- **Primary key choices**: natural key vs **surrogate key** (system-generated, e.g. auto-increment). A surrogate key is short, numeric, stable and avoids composite keys in relationships.
- **Special design cases**: 1:1 relationships, time-variant data (history), fan traps and **chasm traps** (caused by missing relationships), design of multivalued attributes.
- **Entity clustering** for big models.

---

## 6. Normalization (Chapter 6)

**Purpose**
- Normalization removes redundancy and the update, insert and delete anomalies.
- It is done step by step, each step a **normal form (NF)**.
- **Dependency diagram** shows all dependencies in a table.

**The normal forms**
- **1NF**: no multivalued attributes, no repeating groups; every value is **atomic**; each row needs a PK.
  - Steps: move repeating data out, identify the PK, identify all dependencies.
- **2NF**: in 1NF and **no partial dependencies** (no non-key attribute depends on only part of a composite PK).
- **3NF**: in 2NF and **no transitive dependencies** (no non-key attribute depends on another non-key attribute).
- **BCNF**: every determinant is a candidate key. Used when a table has several candidate keys with overlapping composite keys and 3NF still has anomalies.
- **4NF**: no multivalued dependencies.
- **Denormalization**: deliberately put back some redundancy to make queries faster. It trades integrity risk for speed.

**Design process around normalization**
- Identify all PKs, all attributes and all relationships.
- Consider data granularity, historical accuracy and derived attributes.
- Normalization is only part of the design work; performance may need other choices.

---

## 7. SQL — Data Definition (Chapter 7, L19, L25–26)

**Two sides of SQL**
- **DDL** (Data Definition Language): create and change objects — `CREATE`, `ALTER`, `DROP`.
- **DML** (Data Manipulation Language): work with rows — `INSERT`, `UPDATE`, `DELETE`, `SELECT`.
- A **query** is a SQL statement you run. SQL is **nonprocedural**: say what, not how.

**Databases and schemas**
- `SHOW DATABASES;` `CREATE DATABASE name;` `CREATE SCHEMA name;` `DROP DATABASE name;`
- In MySQL, schema = database. `USE dbname;` `SHOW TABLES;` `DESCRIBE tablename;`

**Data types**
- Numeric: `NUMBER`, `INT`, `SMALLINT`, `DECIMAL(p,s)` (MySQL has no `NUMBER`).
- Character: `CHAR(n)` fixed length, `VARCHAR(n)` variable length.
- Date: `DATE` (for example `'DD-MON-YYYY'`, `'MM/DD/YYYY'`).

**Creating tables**
```sql
CREATE TABLE tablename (
  column1 datatype [constraint],
  column2 datatype [constraint],
  PRIMARY KEY (column1),
  FOREIGN KEY (column1) REFERENCES othertable(col),
  CONSTRAINT name CHECK (...)
);
```
- Coding style: one column per line, align the types, capitals for names.

**Constraints**
- `PRIMARY KEY`, `FOREIGN KEY ... REFERENCES`, `NOT NULL`, `UNIQUE`, `DEFAULT`, `CHECK`.
- Column constraint vs table constraint (the `CONSTRAINT` keyword).
- `ON UPDATE CASCADE` / `ON DELETE CASCADE` keep child rows in step with the parent.
- **Entity integrity** and **referential integrity** are enforced by these constraints.

**Indexes**
- An index is an ordered list of keys and pointers to rows. It speeds up access.
- `CREATE [UNIQUE] INDEX idx ON table(col);` `DROP INDEX idx;`
- A PK automatically creates a unique index.

**Changing tables (L25–26)**
- `ALTER TABLE t ADD col type;` — add a column (do not use `NOT NULL` on an existing table without a default).
- `ALTER TABLE t MODIFY col type;` — change a column (data type changes can break FK links).
- `ALTER TABLE t DROP col;` — drop a column (not if it is part of a relationship).
- Add or drop constraints with `ALTER TABLE`; always name your constraints.
- `INSERT INTO newtable SELECT ... FROM oldtable;` copies rows. The new table keeps no PK or integrity rules.
- `DROP TABLE t;` fails if the table is the "one" side of a relationship.

---

## 8. SQL — Data Manipulation (L21–22)

- `INSERT INTO table(cols) VALUES (...);`
  - Text and dates in single quotes; numbers without quotes; one value per column; comma between values.
  - Optional columns: name only the columns you fill, or use `NULL`.
- **Referential order**: insert the parent rows (VENDOR) before the child rows (PRODUCT).
- `COMMIT` saves all changes permanently. `ROLLBACK` undoes everything since the last `COMMIT`.
- `SELECT * FROM table;` — `*` is the wildcard for all columns.
- `UPDATE table SET col = value WHERE condition;` — **no `WHERE` updates every row**.
- `DELETE FROM table WHERE condition;` — **no `WHERE` deletes every row**.

---

## 9. SQL — SELECT Queries (L23–24)

```sql
SELECT columnlist
FROM tablelist
[WHERE conditionlist]
[GROUP BY columnlist]
[HAVING conditionlist]
[ORDER BY columnlist];
```

**WHERE conditions**
- Comparison: `=`, `<`, `>`, `<=`, `>=`, `<>` (or `!=`).
- Character data compares left to right by ASCII value; dates compare in date order.
- Logical operators: `AND`, `OR`, `NOT`. Check the order with parentheses.
- **Rule of precedence**: (1) parentheses, (2) powers, (3) multiply and divide, (4) add and subtract.

**Special operators**
- `BETWEEN a AND b` — inside a range.
- `IS NULL` — value is null.
- `LIKE` — pattern match: `%` = any number of characters, `_` = exactly one character.
- `IN (list)` — matches any value in the list.
- `EXISTS` — true when a subquery returns rows.

**Computed columns and aliases**
- Arithmetic in the select list: `P_QOH * P_PRICE`.
- `AS alias` gives a column a readable name.

**Additional keywords (L27–28)**
- `ORDER BY col [ASC|DESC]` — default is ascending. Several columns give a **cascading order**.
- `DISTINCT` — remove duplicate values.
- **Aggregate functions**: `COUNT`, `MIN`, `MAX`, `SUM`, `AVG`.
  - `COUNT(*)` counts rows; `COUNT(col)` counts non-null values; `COUNT(DISTINCT col)` counts different values.
  - Aggregate functions go in the select list only.
- **Nested (sub)queries**: the inner query runs first, the outer query runs last. Needed for questions like "which product has the highest price?".
- `GROUP BY` — one result row per group; used with aggregate functions.
- `HAVING` — filters groups, like `WHERE` filters rows. `WHERE` cannot test an aggregate.

---

## 10. Joins (Chapter 8, L29)

- A join combines rows from two or more tables into one result. Joins are usually faster than subqueries.
- **Cross join**: every row of table A with every row of table B. `SELECT * FROM a CROSS JOIN b;`
- **Inner join**: only rows that match the condition.
  ```sql
  SELECT m.first_name, m.last_name, v.title
  FROM members m JOIN movies v ON v.id = m.movie_id;
  ```
- **Natural join**: join on the columns with the same name; duplicate columns are removed.
- **Left outer join**: all rows of the left table, plus matches; `NULL` where the right table has no match.
- **Right outer join**: all rows of the right table, plus matches; `NULL` where the left has no match.
- `ON` gives the join condition; `USING` needs columns with the same name.
- Joins can be combined with `WHERE`, `GROUP BY`, subqueries and aggregate functions.

---

## 11. Triggers (MySQL)

- A **trigger** is a stored block of SQL that runs automatically when a table event happens.
- Events: `BEFORE` or `AFTER` an `INSERT`, `UPDATE` or `DELETE`.
- Uses: enforce business rules, keep audit/history rows, validate data, cascade changes.
- In MySQL a trigger uses `NEW` (the new row) and `OLD` (the old row) values.
- Triggers add work to every write, so use them with care.

---

## 12. Quick revision sheet

| Concept | One-line meaning |
|---|---|
| Data / Information | Raw facts / processed facts with meaning |
| Metadata | Data about data |
| DBMS | Software that stores and controls the database |
| Entity | Object of interest (table) |
| Attribute | Characteristic of an entity (column) |
| Relationship | Association between entities |
| Cardinality | Min and max number of related rows |
| PK | Unique identifier of a row |
| FK | Column that refers to another table's PK |
| Entity integrity | PK is never null |
| Referential integrity | FK must match an existing PK |
| 1NF | Atomic values, no repeating groups |
| 2NF | 1NF + no partial dependency |
| 3NF | 2NF + no transitive dependency |
| BCNF | Every determinant is a candidate key |
| DDL | CREATE / ALTER / DROP |
| DML | INSERT / UPDATE / DELETE / SELECT |
| Join | Combine rows from several tables |
| Aggregate | COUNT, MIN, MAX, SUM, AVG |
| Trigger | Automatic SQL on INSERT / UPDATE / DELETE |

**Course assessment (from chapter 1 slides):** attendance 5%, class activities 5%, homework 20%, quizzes 10%, project 20%, final exam 40%.
