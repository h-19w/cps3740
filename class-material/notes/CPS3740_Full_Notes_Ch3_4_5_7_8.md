# CPS3740 — Full Notes for Chapters 3, 4, 5, 7 and 8

These notes come from the course slides: `ch3.ppt`, `Ch04 ER Modeling.pptx`, `ch5.ppt`, the SQL slides `L19` to `L28`, and the join slides `L29`.

Every code block here is also in `CPS3740_Notes_Code_Ch3_4_5_7_8.sql`. That file is one runnable script for MySQL. I ran it on MySQL and it finished with no error and no warning.

| Chapter | Topic | Source |
|---|---|---|
| 3 | The relational database model | `ch3.ppt` |
| 4 | Entity relationship (ER) modeling | `Ch04 ER Modeling.pptx` |
| 5 | Advanced data modeling | `ch5.ppt` |
| 7 | Introduction to SQL | `L19`–`L28` |
| 8 | Joining database tables | `L29-Join-Ch08.pptx` |

---

# Chapter 3 — The Relational Database Model

## 3.1 A logical view of data

- The relational model shows data **logically**, not physically.
- You see tables, rows and columns. You do not see where the data sits on the disk.
- It gives **structural independence** and **data independence**:
  - Structural independence: you can change the file structure and the application still works.
  - Data independence: you can change the data storage and the application still works.
- The relational model looks like a file, so it is easy to understand.
- It is easier to understand than the older hierarchical and network models.

## 3.2 Tables and their parts

A table is the basic building block of a relational database.

| Term | Meaning |
|---|---|
| Relation | The table itself |
| Tuple | A row (one record) |
| Attribute | A column (one field) |
| Degree | The number of attributes (columns) |
| Cardinality | The number of tuples (rows) |

Rules for a relational table:

- Each table has a unique name.
- Each row is unique. No two rows are identical.
- Each column has a unique name inside its table.
- The order of rows does not matter.
- The order of columns does not matter.
- Each cell holds **one atomic value**. No repeating groups.

```sql
-- A relation (table) with degree 4. Cardinality = number of rows.
CREATE TABLE VENDOR (
    V_CODE     INT          NOT NULL,   -- PK, no nulls
    V_NAME     VARCHAR(35)  NOT NULL,
    V_CONTACT  VARCHAR(15),
    V_STATE    CHAR(2),
    PRIMARY KEY (V_CODE)
);
```

## 3.3 Keys

A **key** is one or more attributes that determine other attributes.

- The key role is based on **determination**.
- If you know the value of attribute A, you can determine the value of attribute B.

**Functional dependence:** attribute B is functionally dependent on A when all rows that agree in value for A also agree in value for B.

Example: `STU_NUM` determines `STU_LNAME`. So `STU_LNAME` is functionally dependent on `STU_NUM`.

| Key type | Meaning |
|---|---|
| Superkey | Any attribute set that uniquely identifies a row |
| Candidate key | A minimal superkey. No unnecessary attribute |
| Primary key (PK) | The candidate key chosen to identify rows |
| Foreign key (FK) | An attribute whose values match the primary key values in a related table |
| Secondary key | A key used only for data retrieval, not for unique identification |
| Composite key | A primary key made of more than one attribute |

```sql
-- V_CODE is the PK in VENDOR and the FK in PRODUCT.
-- This is how the 1:M relationship is implemented.
CREATE TABLE PRODUCT (
    P_CODE     VARCHAR(10)  NOT NULL,
    P_DESCRIPT VARCHAR(35)  NOT NULL,
    P_PRICE    DECIMAL(8,2) NOT NULL,
    V_CODE     INT,
    PRIMARY KEY (P_CODE),
    FOREIGN KEY (V_CODE) REFERENCES VENDOR (V_CODE)
        ON UPDATE CASCADE     -- a PK change copies to the child rows
);

-- Composite key: the row is identified by two attributes together.
CREATE TABLE LINE (
    INV_NUM   INT      NOT NULL,
    LINE_NUM  SMALLINT NOT NULL,
    LINE_UNITS SMALLINT NOT NULL,
    PRIMARY KEY (INV_NUM, LINE_NUM)
);
```

Rules for the primary key:

- Each row must be uniquely identifiable.
- The primary key cannot be null.
- The primary key should not change.
- Use the smallest possible set of attributes.

## 3.4 Integrity rules

**Entity integrity:** the primary key must be unique and cannot be null. Each row must have a full primary key.

**Referential integrity:** a foreign key must either be null or match an existing primary key value in the related table. The FK must point to a valid row.

- Many relational database management systems (RDBMSs) enforce these rules automatically.
- It is still safer to design the application so it also follows the rules.
- Designers use **flags** to avoid nulls. A flag shows that a value is absent, for example `0` for "no" and `1` for "yes".

## 3.5 Nulls

A null means **no data entry**. It is not zero and not a blank string.

- Nulls are **not permitted in a primary key**.
- You should avoid nulls in other attributes.
- A null can mean:
  - the value is unknown;
  - the value is known but missing;
  - the value is "not applicable".
- Nulls cause problems:
  - Functions such as `COUNT`, `AVERAGE` and `SUM` give wrong or unexpected results.
  - Logical problems appear when tables are linked.

## 3.6 Relational set operators

**Relational algebra** defines a theoretical way to work with table contents. Operators on existing relations produce new relations.

| Operator | What it does |
|---|---|
| SELECT (restrict) | Returns rows that match a condition |
| PROJECT | Returns chosen columns |
| UNION | Returns all rows from both tables, duplicates removed |
| INTERSECT | Returns rows that appear in both tables |
| DIFFERENCE (MINUS) | Returns rows in the first table that are not in the second |
| PRODUCT (CARTESIAN) | Returns every pairing of rows from both tables |
| JOIN | Links tables on common values in common attributes |
| DIVIDE | Returns rows that match all rows of a second table |

```sql
-- UNION: rows from both tables, duplicates removed
SELECT STU_NUM FROM STUDENT_A
UNION
SELECT STU_NUM FROM STUDENT_B;

-- INTERSECT: rows in both tables
SELECT STU_NUM FROM STUDENT_A
WHERE STU_NUM IN (SELECT STU_NUM FROM STUDENT_B);

-- DIFFERENCE (EXCEPT): rows in A that are not in B
SELECT STU_NUM FROM STUDENT_A
WHERE STU_NUM NOT IN (SELECT STU_NUM FROM STUDENT_B);

-- PRODUCT: every row of A with every row of B
SELECT A.STU_NUM AS A_NUM, B.STU_NUM AS B_NUM
FROM STUDENT_A AS A CROSS JOIN STUDENT_B AS B;

-- PROJECT: columns only.  SELECT: rows only
SELECT STU_LNAME FROM STUDENT_A;
SELECT * FROM STUDENT_A WHERE STU_NUM = '102';
```

MySQL 8.0.31 and later also accept `INTERSECT` and `EXCEPT` as real keywords.

Types of join:

- **Natural join:** links tables by selecting rows with common values in common attributes. It does not need a join column list because the common attributes have the same name.
- **Equijoin:** links tables on an equality condition that compares specified columns.
- **Theta join:** uses any comparison operator other than equality, for example `>` or `<`.
- **Outer join:** keeps matched pairs and also keeps unmatched rows. The unmatched side is filled with nulls.

## 3.7 The data dictionary and the system catalog

- **Data dictionary:** a detailed account of all tables in the user/designer database. It holds at least all attribute names and characteristics for each table.
- It contains **metadata** — data about data.
- **System catalog:** a detailed system data dictionary. It describes all objects in the database.

## 3.8 Relationships within the relational database

| Relationship | Notes |
|---|---|
| 1:M | The relational modeling ideal. It should be the norm |
| 1:1 | Should be rare. Sometimes it means the entities were not defined well, or two entities belong in one table. Some conditions still require it |
| M:N | Cannot be implemented as it is in the relational model. It must be broken into 1:M relationships |

How to handle M:N:

- Break the M:N relationship into a set of 1:M relationships.
- Create a **composite entity** (also called a linking or bridge table).
- The composite entity includes the primary keys of the two linked tables as foreign keys. These FKs usually form its composite primary key.

The 1:M relationship:

- One entity is related to many rows of another entity.
- Found in every database environment.
- Implemented by putting the PK of the "one" side into the "many" side as an FK.

## 3.9 Data redundancy

- Data redundancy means the same data is stored more than once.
- Redundancy leads to **data anomalies**: insertion, update and deletion problems.
- Redundancy can destroy the effectiveness of the database.
- Control redundancy by sharing common attributes between tables.
- **The foreign key is crucial** to control redundancy.
- Sometimes redundancy is necessary, for example to keep a history or to speed up a query.

## 3.10 Indexes

- An index is an orderly arrangement used to access rows in a table.
- More formally, an index is an ordered arrangement of **keys and pointers**.
- Each key points to the location of the data identified by the key.
- **Index key:** the index's reference point.
- **Unique index:** the index key can have only one pointer value (one row) linked to it.
- Each index belongs to only one table.
- Indexes make searches faster, but they take space and slow down inserts and updates.

```sql
CREATE INDEX P_INDATEX ON PRODUCT (P_INDATE);
CREATE UNIQUE INDEX P_CODEX ON PRODUCT (P_CODE);
SHOW INDEX FROM PRODUCT;
DROP INDEX P_INDATEX ON PRODUCT;   -- MySQL needs the table name on DROP INDEX
```

## 3.11 Codd's relational database rules

- In 1985, E. F. Codd published a list of 12 rules to define a relational database system.
- The rules separate true relational products from products that were only marketed as "relational".
- Even dominant database vendors do not fully support all 12 rules.

## Chapter 3 — key points

- Tables are the basic building blocks.
- Keys are central, and keys define functional dependencies.
- Each table row needs a primary key that uniquely identifies all attributes.
- Tables are linked by common attributes (PK to FK).
- The model supports relational algebra: SELECT, PROJECT, JOIN, INTERSECT, UNION, DIFFERENCE, PRODUCT, DIVIDE.

---

# Chapter 4 — Entity Relationship (ER) Modeling

## 4.1 What the ERD is

- The **entity relationship diagram (ERD)** shows the conceptual database as the end user sees it.
- It is a design tool. It is not the final physical database.
- Content of this chapter: entity, attribute, relationship.

## 4.2 Entities

- An **entity** is an object of interest to the end user.
- An entity refers to the **entity set**, not to one single occurrence.
- An **entity instance** (entity occurrence) is one row.
- Mapping: entity = table, entity instance = row.
- Draw an entity as a **rectangle** with the entity name inside.
- The name is a noun in capital letters, for example `STUDENT`, `INVOICE`.

## 4.3 Attributes

Attributes are the characteristics of an entity.

| Type | Meaning | Example |
|---|---|---|
| Required | Must have a value | `STU_LNAME` |
| Optional | May have no value | `STU_PHONE` |
| Domain | The set of all possible values for the attribute | GPA has the domain (0,4) |
| Identifier | One or more attributes that uniquely identify each instance. It becomes the primary key | `STU_NUM` |
| Composite identifier | A primary key made of more than one attribute | `(INV_NUM, LINE_NUM)` |
| Composite attribute | Can be divided into smaller attributes | `ADDRESS` → street, city, state, zip |
| Simple attribute | Cannot be divided | age, sex, marital status |
| Single-valued attribute | Has only one value | one Social Security number per person |
| Multivalued attribute | Can have many values | a person's several phone numbers |
| Derived attribute | Calculated from other attributes | age from date of birth; order total price |

Notes:

- Two attributes may share a domain. `PROFESSOR.ADDRESS` and `STUDENT.ADDRESS` can share one address domain.
- A single-valued attribute is not always simple. `ADDRESS` is single-valued but composite.
- To make detailed queries easier, change composite attributes into a series of simple attributes.
- Put a derived attribute in the model only when it is needed often and the cost of calculating it is high.

## 4.4 How to implement a multivalued attribute

Two ways:

1. **Create several new attributes** in the same entity, one for each component of the multivalued attribute. This works only for a fixed, small number of values.
2. **Create a new entity** that holds the components. The new entity has a 1:M relationship with the original entity. This is the better and more flexible way.

## 4.5 Relationships

- A **relationship** is an association between entities.
- A **participant** is an entity that takes part in a relationship.
- Each relationship has a name that describes it, normally a verb: `STUDENT takes CLASS`.
- Relationship names should be active and clear from both directions.

## 4.6 Connectivity and cardinality

- **Cardinality** expresses the minimum and maximum number of entity occurrences that relate to one occurrence of the related entity.
- It is written as a pair: `(min, max)`.

Common cardinality patterns:

| Pattern | Meaning |
|---|---|
| (1,1) | Exactly one |
| (0,1) | Zero or one |
| (1,N) | One or more |
| (0,N) | Zero or more |

**Connectivity** describes the relationship class: 1:1, 1:M or M:N. It comes from the maximum values.

## 4.7 Existence dependence

- An entity is **existence-dependent** when it can exist only if it is related to another entity.
- Example: an `EMPLOYEE` claims a `DEPENDENT`. The dependent cannot exist without the employee.
- Entity types:
  - **Strong entity** (regular entity): exists on its own.
  - **Weak entity**: exists only with its parent.

## 4.8 Relationship strength

Relationship strength depends on how the primary key of the related entity is defined. To implement a relationship, the PK of one entity appears as an FK in the related entity.

| Type | Rule |
|---|---|
| Weak (non-identifying) relationship | The PK of the related entity does **not** contain a PK component of the parent entity |
| Strong (identifying) relationship | The PK of the related entity **does** contain a PK component of the parent entity |

**Weak entity** — it must meet two conditions:

1. It is existence-dependent. It cannot exist without the entity it is related to.
2. Its primary key is partly or fully derived from the parent entity in the relationship.

A weak entity is drawn with a double rectangle, and its weak relationship with a double diamond.

## 4.9 Relationship participation

| Participation | Meaning | Example |
|---|---|---|
| Optional | An occurrence does not need a matching occurrence in the relationship | A `COURSE` may have no `CLASS` yet |
| Mandatory | An occurrence must have a matching occurrence | A `CLASS` must belong to a `COURSE` |

The minimum cardinality shows participation: `0` = optional, `1` = mandatory.

## 4.10 Relationship degree

- **Degree** = the number of entities that take part in the relationship.
- **Unary:** one entity relates to itself. Also called a recursive relationship.
- **Binary:** two entities. This is the most common.
- **Ternary:** three entities.
- **Higher-degree:** more than three entities. Rare, and hard to read.

**Recursive relationship:** a relationship between occurrences of the same entity set. Example: an `EMPLOYEE` manages other `EMPLOYEE`s.

## 4.11 From the ERD to tables (code)

Each ER construct has one standard way to become a table.

**1. Strong entity → table. Composite attribute → simple columns.**

```sql
-- ADDRESS is split into street, city, state, zip.
CREATE TABLE STUDENT (
    STU_NUM    CHAR(6)     NOT NULL,
    STU_LNAME  VARCHAR(15) NOT NULL,
    STU_FNAME  VARCHAR(15) NOT NULL,
    STU_DOB    DATE,
    STU_STREET VARCHAR(30),
    STU_CITY   VARCHAR(20),
    STU_STATE  CHAR(2),
    STU_ZIP    CHAR(5),
    PRIMARY KEY (STU_NUM)
);
```

**2. Weak entity → table with a composite PK that includes the parent PK.**

```sql
CREATE TABLE LINE (
    INV_NUM    INT           NOT NULL,
    LINE_NUM   SMALLINT      NOT NULL,
    LINE_PRICE DECIMAL(8,2)  NOT NULL,
    PRIMARY KEY (INV_NUM, LINE_NUM),          -- parent PK + partial key
    FOREIGN KEY (INV_NUM) REFERENCES INVOICE (INV_NUM)
        ON DELETE CASCADE
);
```

**3. Multivalued attribute → new table with a 1:M relationship.**

```sql
-- Do NOT make STU_PHONE1, STU_PHONE2, ...
CREATE TABLE STU_PHONE (
    STU_NUM    CHAR(6)  NOT NULL,
    PHONE_NO   CHAR(12) NOT NULL,
    PHONE_TYPE CHAR(4)  DEFAULT 'HOME',
    PRIMARY KEY (STU_NUM, PHONE_NO),
    FOREIGN KEY (STU_NUM) REFERENCES STUDENT (STU_NUM)
        ON DELETE CASCADE
);
```

**4. M:N relationship → bridge table with two FKs.**

```sql
-- STUDENT takes CLASS is M:N. ENROLL breaks it into two 1:M relationships.
CREATE TABLE ENROLL (
    STU_NUM      CHAR(6) NOT NULL,
    CLASS_CODE   CHAR(5) NOT NULL,
    ENROLL_GRADE CHAR(2),
    PRIMARY KEY (STU_NUM, CLASS_CODE),
    FOREIGN KEY (STU_NUM)    REFERENCES STUDENT (STU_NUM),
    FOREIGN KEY (CLASS_CODE) REFERENCES CLASS    (CLASS_CODE)
);
```

**5. Derived attribute → do not store it. Calculate it.**

```sql
SELECT STU_NUM, STU_LNAME,
       TIMESTAMPDIFF(YEAR, STU_DOB, CURDATE()) AS STU_AGE
FROM STUDENT;
```

**6. Test the design with a query that uses the FK.**

```sql
SELECT P_CODE, P_DESCRIPT, V_NAME
FROM PRODUCT JOIN VENDOR ON PRODUCT.V_CODE = VENDOR.V_CODE;
```

## Chapter 4 — quick check

- Entity = rectangle. Attribute = oval. Relationship = diamond. Weak entity = double rectangle.
- Ask three questions for each relationship: who takes part, what is the connectivity, and what is the participation.

---

# Chapter 5 — Advanced Data Modeling (EER)

## 5.1 The extended ER model

- The **extended entity relationship (EER) model** adds more semantic constructs to the original ER model.
- A diagram made with this model is an **EER diagram (EERD)**.
- The main additions are **entity supertypes**, **entity subtypes** and **entity clusters**.

## 5.2 Entity supertypes and subtypes

| Term | Meaning |
|---|---|
| Entity supertype | A generic entity type related to one or more subtypes. Holds the **common** characteristics |
| Entity subtype | A subgroup of the supertype. Holds the **unique** characteristics of that group |

Rules:

- A subtype exists only in the context of its supertype.
- Every subtype has only one supertype to which it is directly related.
- **Inheritance:** a subtype inherits the attributes and relationships of its supertype.
- All subtypes inherit their primary key from the supertype.
- At the implementation level, the supertype and each subtype keep a **1:1 relationship**.
- Lower-level subtypes inherit all attributes and relationships from all upper-level supertypes.
- Supertypes and subtypes describe an **IS-A** relationship: `PILOT` is an `EMPLOYEE`.

**Specialization hierarchy:** a diagram that shows the arrangement and relationships between supertypes and subtypes.

Why use subtypes:

- To avoid nulls in a big table where many attributes apply only to some rows.
- To show attributes that apply only to one group.
- To share common attributes through inheritance.

## 5.3 Subtype discriminator, completeness and disjointness

- **Subtype discriminator:** the attribute that decides which subtype a supertype occurrence belongs to. Example: `EMP_TYPE` with values `P` (pilot) and `C` (crew).
- **Completeness constraint:**
  - **Partial completeness:** some supertype instances do not belong to any subtype.
  - **Total completeness:** every supertype instance belongs to at least one subtype.
- **Disjoint / overlapping constraint:**
  - **Disjoint:** a supertype instance belongs to only one subtype.
  - **Overlapping:** a supertype instance can belong to more than one subtype.

## 5.4 Entity clusters

- An **entity cluster** is a virtual entity type.
- It represents multiple entities and relationships in an ERD.
- It is formed by combining multiple interrelated entities and relationships into a single object.
- It makes a large, complex ERD easier to read. It does not change the logical design.

## 5.5 Entity integrity: selecting primary keys

The primary key is the most important characteristic of an entity.

- The primary key is one attribute or a combination of attributes.
- Its function is to **guarantee entity integrity**.
- Primary keys and foreign keys work together to implement relationships.
- A good primary key choice has a direct effect on efficiency and effectiveness.

| Key type | Meaning |
|---|---|
| Natural key | An identifier that already exists in the real world. Example: a student number or a Social Security number |
| Surrogate key | A system-created value with no real-world meaning. Example: an auto-increment number |

Characteristics of a good primary key:

- Must have **unique** values.
- Should be **nonintelligent** (no meaning inside the value).
- Must **not change** over time.
- Should be numeric, or made of a single attribute.
- Should be short and simple.

**Composite keys** are useful for:

- M:N relationships (in the linking table).
- Weak (strong-identifying) entities.

Use a **surrogate key** when there is no suitable natural key, or when the natural key changes or is long.

## 5.6 Design cases

**Design case 1 — 1:1 relationship.** Place the PK of one entity as an FK in the other. Choose the placement that:
- puts the FK in the optional entity, or
- causes the fewest nulls, or
- matches the role that each entity plays.

**Design case 2 — 1:M relationship.** Put the PK of the "one" side into the "many" side as an FK. This is the normal relational design.

**Design case 3 — the fan trap.** A **design trap** happens when a relationship is identified in the wrong or incomplete way, so the model does not match the real world.
- The most common design trap is the **fan trap**.
- A fan trap happens when one entity is in **two 1:M relationships** with other entities.
- It produces an association between the other entities that the model does not express.
- Fix: add the missing entity, or restructure the relationships.

**Design case 4 — redundant relationships.** Redundancy is seldom a good thing.
- A redundant relationship happens when there are **multiple relationship paths** between the same related entities.
- The main concern is that the redundant paths stay **consistent** across the model.
- Some designs keep a redundant relationship on purpose, to simplify the design or to speed up access.

**Time-variant data.** Data whose values change over time, so you must keep a history.
- To keep a history: create an entity with the new value, the date of change, and other time-related data.
- That entity keeps a 1:M relationship with the entity whose history you track.

**Special data modeling cases from the slides:**

- Multivalued attributes → separate entity with a 1:M relationship.
- Derived attributes → usually calculated when needed, not stored.
- Weak entity → PK partly taken from the parent.

## 5.7 Data modeling checklist

The data modeling checklist is a way to check that the ERD meets the minimum requirements. Check:

- All entities are named, and each name is a noun.
- All relationships are named, and each name is a verb.
- All relationships have connectivity and cardinality.
- Every entity has a primary key.
- Every FK points to a valid PK.
- No M:N relationship is left unresolved.
- No redundant relationship is left unexplained.
- No fan trap, and no entity with many nulls that should be a subtype.

## 5.8 From the EER model to tables (code)

**Supertype and subtypes.** Put the common attributes in the supertype table. Put the unique attributes in each subtype table. The subtype PK is also an FK to the supertype, so the link is 1:1.

```sql
CREATE TABLE EMPLOYEE (
    EMP_NUM       INT         NOT NULL,
    EMP_LNAME     VARCHAR(15) NOT NULL,
    EMP_FNAME     VARCHAR(15) NOT NULL,
    EMP_TYPE      CHAR(1)     NOT NULL,       -- subtype discriminator
    PRIMARY KEY (EMP_NUM),
    CONSTRAINT CHK_EMP_TYPE CHECK (EMP_TYPE IN ('P', 'C'))
);

CREATE TABLE PILOT (
    EMP_NUM      INT         NOT NULL,
    PIL_LICENSE  VARCHAR(15) NOT NULL,
    PRIMARY KEY (EMP_NUM),
    FOREIGN KEY (EMP_NUM) REFERENCES EMPLOYEE (EMP_NUM)
        ON DELETE CASCADE                     -- 1:1 link
);

CREATE TABLE CREW (
    EMP_NUM       INT         NOT NULL,
    CREW_POSITION VARCHAR(20) NOT NULL,
    PRIMARY KEY (EMP_NUM),
    FOREIGN KEY (EMP_NUM) REFERENCES EMPLOYEE (EMP_NUM)
        ON DELETE CASCADE
);
```

Read the full row by joining the supertype and the subtype:

```sql
SELECT E.EMP_NUM, E.EMP_LNAME, E.EMP_TYPE, P.PIL_LICENSE
FROM EMPLOYEE AS E
JOIN PILOT    AS P ON P.EMP_NUM = E.EMP_NUM;
```

**Surrogate key.** Let the DBMS create the value.

```sql
CREATE TABLE CUSTOMER (
    CUST_ID   INT         NOT NULL AUTO_INCREMENT,
    CUST_NAME VARCHAR(35) NOT NULL,
    CUST_CITY VARCHAR(20),
    PRIMARY KEY (CUST_ID)
);
INSERT INTO CUSTOMER (CUST_NAME, CUST_CITY) VALUES ('Amoire', 'Bowling Green');
```

**Time-variant data.** Keep a history table with a start date and an end date.

```sql
CREATE TABLE PRICE_HISTORY (
    P_CODE      VARCHAR(10)  NOT NULL,
    PRICE_START DATE         NOT NULL,
    PRICE_END   DATE,
    P_PRICE     DECIMAL(8,2) NOT NULL,
    PRIMARY KEY (P_CODE, PRICE_START),
    FOREIGN KEY (P_CODE) REFERENCES PRODUCT (P_CODE)
        ON DELETE CASCADE
);

INSERT INTO PRICE_HISTORY VALUES
('11QER/31', '2026-01-01', '2026-11-02', 104.99),
('11QER/31', '2026-11-03', NULL,         109.99);   -- current price

SELECT * FROM PRICE_HISTORY WHERE P_CODE = '11QER/31' ORDER BY PRICE_START;
```

**Fan trap check.** One entity in two 1:M relationships hides the link between the two child entities. To read the missing link, you must add the missing entity and its relationship.

```sql
-- DEPT -> EMPLOYEE and DEPT -> PROJECT: no direct path from EMPLOYEE to PROJECT
CREATE TABLE DEPT (
    DEPT_CODE CHAR(4)     NOT NULL,
    DEPT_NAME VARCHAR(20) NOT NULL,
    PRIMARY KEY (DEPT_CODE)
);

CREATE TABLE EMP_DEPT (
    EMP_NUM   INT    NOT NULL,
    DEPT_CODE CHAR(4),
    PRIMARY KEY (EMP_NUM),
    FOREIGN KEY (EMP_NUM)   REFERENCES EMPLOYEE (EMP_NUM) ON DELETE CASCADE,
    FOREIGN KEY (DEPT_CODE) REFERENCES DEPT (DEPT_CODE)
);
```

## Chapter 5 — quick check

- Supertype = common data. Subtype = unique data. Link = 1:1 at implementation.
- Discriminator decides the subtype. Completeness = partial or total. Disjointness = disjoint or overlapping.

---

# Chapter 7 — Introduction to SQL

## 7.1 The two sides of SQL

SQL = **DDL + DML**.

| Part | Full name | What it does |
|---|---|---|
| DDL | Data definition language | Creates database objects: tables, indexes, views. Also defines access rights |
| DML | Data manipulation language | Inserts, updates, deletes and retrieves data in tables |

- At the heart of SQL is the **query** — a SQL statement that you execute.
- A query answers questions such as "which products cost more than $100?" or "how many employees were hired since 2008?".
- Business rules drive the design. From the slides:
  - A customer may generate many invoices. Each invoice comes from one customer.
  - An invoice contains one or more invoice lines. Each invoice line belongs to one invoice.

## 7.2 Create a database

Before you can use a new RDBMS, you must do two things:

1. Create the database structure.
2. Create the tables that hold the user data.

A **schema** is a group of database objects, such as tables and indexes, that are related to each other. In MySQL, **a schema is the same as a database**.

```sql
SHOW DATABASES;
CREATE SCHEMA name1;
CREATE DATABASE name2;
DROP DATABASE name;
USE database_name;
SHOW TABLES;
DESCRIBE table_name;
DROP TABLE table_name;
```

### Sample data for the whole chapter (code)

Run this block once. Every query in Chapter 7 uses these rows.

```sql
DROP DATABASE IF EXISTS cps3740_notes;
CREATE DATABASE cps3740_notes;
USE cps3740_notes;

CREATE TABLE VENDOR (
    V_CODE    INT         NOT NULL,
    V_NAME    VARCHAR(35) NOT NULL,
    V_STATE   CHAR(2),
    V_ORDER   CHAR(1),
    PRIMARY KEY (V_CODE)
);

CREATE TABLE PRODUCT (
    P_CODE     VARCHAR(10)  NOT NULL,
    P_DESCRIPT VARCHAR(50)  NOT NULL,
    P_INDATE   DATE         NOT NULL,
    P_QOH      SMALLINT     NOT NULL,
    P_MIN      SMALLINT     NOT NULL,
    P_PRICE    DECIMAL(8,2) NOT NULL,
    P_DISCOUNT DECIMAL(4,2) NOT NULL DEFAULT 0,
    V_CODE     INT,
    PRIMARY KEY (P_CODE),
    FOREIGN KEY (V_CODE) REFERENCES VENDOR (V_CODE) ON UPDATE CASCADE
);

INSERT INTO VENDOR VALUES
(21225, 'Bryson, Inc.',   'TN', 'Y'),
(21226, 'SuperLoo, Inc.', 'FL', 'N'),
(21231, 'D&E Supply',     'TN', 'Y'),
(21344, 'Gomez Bros.',    'KY', 'N');

INSERT INTO PRODUCT VALUES
('11QER/31', 'Power painter, 15 psi., 3-nozzle', '2026-11-03',  8, 5, 109.99, 0.00, 21225),
('13-Q2/P2', '7.25-in. pwr. saw blade',          '2026-11-15', 32,15,  14.99, 0.05, 21225),
('14-Q1/L3', '9.00-in. pwr. saw blade',          '2026-10-20', 18,12,  17.49, 0.00, 21231),
('1546-QQ2', 'Hrd. cloth, 1/4-in., 2-1/2-in.',   '2026-11-22', 15, 8,  39.95, 0.05, 21344);
```

## 7.3 Data types

Data-type choice depends on the nature of the data and on how you will use it.

| Type | MySQL version | Meaning |
|---|---|---|
| `CHAR(n)` | `CHAR(n)` | Fixed-length character data |
| `VARCHAR(n)` | `VARCHAR(n)` | Variable-length character data |
| `NUMBER(9,2)` | `DECIMAL(9,2)` | Numeric data with 2 decimal places and up to 9 digits |
| `INTEGER` | `INT` | Whole numbers only |
| `SMALLINT` | `SMALLINT` | Small whole numbers only |
| `DATE` | `DATE` | Dates. Common formats: `DD-MON-YYYY`, `DD-MON-YY`, `MM/DD/YYYY`, `MM/DD/YY` |

Important MySQL note from the slides: `NUMBER(x,x)` is **not** a MySQL data type. Use `DECIMAL(x,x)` instead.

## 7.4 Create a table

```sql
CREATE TABLE tablename (
    column1  data_type  [constraint],
    column2  data_type  [constraint],
    PRIMARY KEY (column1 [, column2]),
    FOREIGN KEY (column1 [, column2]) REFERENCES tablename,
    CONSTRAINT constraint_name
);
```

Coding conventions:

- Write one line per column definition.
- Use spaces to line up the data types and constraints.
- Write table names and column names in full capitals.

## 7.5 Constraints

| Constraint | Rule |
|---|---|
| `PRIMARY KEY` | Unique identification. No nulls. A DBMS creates a unique index automatically |
| `FOREIGN KEY ... REFERENCES` | Referential integrity. The value must exist in the parent table |
| `NOT NULL` | The column does not accept nulls |
| `UNIQUE` | All values in the column must be different |
| `DEFAULT` | Sets a value when a new row is added and no value is given |
| `CHECK` | Validates a value when it is entered. Example: the minimum order value must be at least 10 |

- **Entity integrity:** the PK is unique and never null.
- **Referential integrity:** you cannot delete a vendor from `VENDOR` if a `PRODUCT` row still refers to it. If a `V_CODE` changes, the change must be reflected in `PRODUCT`.

You can define a constraint in two places:

- In the column definition — a **column constraint**.
- With the `CONSTRAINT` keyword — a **table constraint**.

Always name your constraints. Then you can remove them later.

MySQL example from the slides:

```sql
FOREIGN KEY (V_CODE) REFERENCES VENDOR(V_CODE) ON UPDATE CASCADE
```

`ON UPDATE CASCADE` copies a parent key change to the child rows.

## 7.6 Indexes

An index is an ordered arrangement of keys and pointers for fast access to rows.

```sql
CREATE [UNIQUE] INDEX indexname ON tablename (column1 [, column2]);
CREATE INDEX P_INDATEX ON PRODUCT (P_INDATE);
CREATE UNIQUE INDEX P_CODEX ON PRODUCT (P_COD);
DROP INDEX indexname;
```

- Each index belongs to one table.
- When you declare a primary key, the DBMS creates a unique index automatically.
- You often need extra indexes for other search columns.

## 7.7 Add rows — INSERT

```sql
INSERT INTO PRODUCT (P_CODE, P_DESCRIPT, P_PRICE, V_CODE)
VALUES ('1546-QQ2', 'Hammer', 12.5, 21225);
```

Rules:

- Put the row values between parentheses after the `VALUES` keyword.
- Put character and date values between apostrophes.
- Do not put numbers between apostrophes.
- Separate attribute entries with commas.
- You need a value for each column, unless the column is optional.

Order of inserts matters:

- `PRODUCT` uses `V_CODE` to reference `VENDOR`.
- If the vendor row does not exist yet, you get an integrity violation.
- So insert the `VENDOR` rows **before** the `PRODUCT` rows.

Nulls and optional attributes:

- A `NULL` entry is accepted only if the column allows nulls. If `NOT NULL` was declared, the insert fails.
- When many attributes are optional, list only the attributes that have values in the `INSERT` statement.

## 7.8 Save and undo — COMMIT and ROLLBACK

- Changes are not saved on disk until you close the database, close the program, or use `COMMIT`.
- `COMMIT` permanently saves all changes: rows added, attributes changed, rows deleted.
- `ROLLBACK` undoes all changes since the last `COMMIT`.
- The purpose of `COMMIT` and `ROLLBACK` is to keep database updates safe in transaction management.

## 7.9 List rows — SELECT

```sql
SELECT columnlist
FROM tablename
[WHERE conditionlist]
[ORDER BY columnlist];
```

- The **column list** is one or more attributes separated by commas.
- `*` is a **wildcard**. It lists all attributes.
- `SELECT * FROM PRODUCT;` returns all rows and all columns.

## 7.10 Select rows with conditions

- `SELECT` returns all rows that match the condition in the `WHERE` clause (the conditional criteria).
- If no row matches, you get a blank result or a "no rows" message.
- Conditions are joined with logical operators.

Comparison operators: `=`, `>`, `<`, `>=`, `<=`, `<>` (also `!=`).

```sql
SELECT P_DESCRIPT, P_INDATE, P_PRICE, V_CODE
FROM PRODUCT
WHERE V_CODE < 21226;

SELECT P_DESCRIPT, P_QOH, P_MIN, P_PRICE
FROM PRODUCT
WHERE P_PRICE <= 10;
```

Comparison on character data:

- The computer stores characters as numbers (ASCII codes), so comparison operators work on strings too.
- String comparisons run from left to right.

```sql
SELECT P_CODE, P_DESCRIPT
FROM PRODUCT
WHERE P_CODE < '1558-QW1';
```

Comparison on dates: use the standard date format.

```sql
SELECT P_DESCRIPT, P_INDATE
FROM PRODUCT
WHERE P_INDATE >= '2010-01-20';
```

## 7.11 Computed columns and aliases

- A computed column is an expression in the column list, for example `P_QOH * P_PRICE`.
- An **alias** gives the column a new name in the output. Use `AS`.

```sql
SELECT P_DESCRIPT, P_QOH, P_PRICE,
       P_QOH * P_PRICE AS TOTVALUE
FROM PRODUCT;
```

**Rule of precedence for arithmetic:**

1. Operations inside parentheses.
2. Power operations.
3. Multiplication and division.
4. Addition and subtraction.

## 7.12 Logical operators: AND, OR, NOT

```sql
WHERE V_CODE = 21344 AND P_PRICE < 10;
WHERE NOT (V_CODE = 21344);
WHERE V_CODE <> 21344;
```

- `AND` — both conditions must be true.
- `OR` — at least one condition must be true.
- `NOT` — reverses a condition.
- `NOT (V_CODE = 21344)` gives the same result as `V_CODE <> 21344`.

## 7.13 Special operators

| Operator | Use |
|---|---|
| `BETWEEN` | Checks whether a value is inside a range |
| `IS NULL` | Checks whether a value is null |
| `LIKE` | Checks whether a value matches a string pattern |
| `IN` | Checks whether a value matches any value in a list |
| `EXISTS` | Checks whether a subquery returns any rows |

```sql
WHERE P_PRICE BETWEEN 10 AND 20;
WHERE V_CODE IS NULL;
WHERE V_CODE IN (21225, 21226, 21344);
WHERE EXISTS (SELECT * FROM PRODUCT WHERE P_PRICE > 100);
```

`LIKE` wildcards:

- `%` means any number of characters, before or after.
  - `'J%'` matches Johnson, Jones, Jernigan, July, J-231Q.
  - `'Jo%'` matches Johnson and Jones.
  - `'%n'` matches Johnson and Jernigan.
- `_` means exactly one character.
  - `'_o_es'` matches Jones, Cones, Cokes, totes, roles.
  - `'_23-456-6789'` matches 123-456-6789 and 223-456-6789.

## 7.14 Order rows — ORDER BY

```sql
SELECT P_DESCRIPT, P_PRICE
FROM PRODUCT
ORDER BY P_PRICE DESC;
```

- The default order is **ascending** (A to Z, low to high).
- Use `ASC` for ascending and `DESC` for descending.
- A **cascading order sequence** sorts on more than one attribute:

```sql
ORDER BY V_CODE, P_PRICE DESC;
```

## 7.15 Unique values — DISTINCT

`DISTINCT` returns only values that are different from one another.

```sql
SELECT DISTINCT V_CODE
FROM PRODUCT;
```

This answers: "how many different vendors are in the PRODUCT table?"

## 7.16 Aggregate functions

| Function | Result |
|---|---|
| `COUNT` | Number of non-null values |
| `MIN` | Lowest value |
| `MAX` | Highest value |
| `SUM` | Total of the values |
| `AVG` | Average of the values |

```sql
SELECT COUNT(*) FROM PRODUCT;
SELECT COUNT(DISTINCT V_CODE) FROM PRODUCT;
SELECT MIN(P_PRICE), MAX(P_PRICE) FROM PRODUCT;
SELECT SUM(P_QOH * P_PRICE) AS TOTVALUE FROM PRODUCT;
SELECT AVG(P_PRICE) FROM PRODUCT;
```

Rules and notes:

- `COUNT` counts only non-null values.
- `MAX(column)` can be used only in the column list of a `SELECT`.
- In a comparison with an equality sign, the right side can hold only one value.
- Nulls cause trouble with `COUNT`, `SUM` and `AVG`.

**Nested query (subquery):** a query inside another query.

- The **inner query** runs first.
- The **outer query** runs last.

```sql
SELECT P_DESCRIPT, P_PRICE
FROM PRODUCT
WHERE P_PRICE = (SELECT MAX(P_PRICE) FROM PRODUCT);
```

## 7.17 Group rows — GROUP BY and HAVING

- `GROUP BY` groups rows that have the same value in a column. It is normally used with an aggregate function.
- `GROUP BY` is valid only together with an aggregate function such as `COUNT`, `MIN`, `MAX`, `AVG` or `SUM`.
- `HAVING` works like `WHERE`, but it applies to the **output of the group**, not to single rows.
- If you use `WHERE` where you need `HAVING`, you get an error.

```sql
SELECT V_CODE, COUNT(*) AS PRODCOUNT
FROM PRODUCT
GROUP BY V_CODE
HAVING COUNT(*) > 1;
```

Difference:

| Clause | Works on |
|---|---|
| `WHERE` | Single rows, before grouping |
| `HAVING` | Groups, after `GROUP BY` |

## 7.18 Additional data definition commands — ALTER TABLE

Options: `ADD`, `MODIFY`, `DROP`.

| Option | Use |
|---|---|
| `ADD` | Add a column |
| `MODIFY` | Change column characteristics |
| `DROP` | Delete a column or a constraint |

```sql
ALTER TABLE PRODUCT ADD COLUMN P_SALECODE CHAR(2);
ALTER TABLE PRODUCT MODIFY P_PRICE DECIMAL(9,2);
ALTER TABLE PRODUCT DROP COLUMN P_SALECODE;
ALTER TABLE PRODUCT ADD CONSTRAINT PRODUCT_PK PRIMARY KEY (P_CODE);
```

Rules and warnings:

- You can also use `ALTER TABLE` to add or remove a table constraint.
- When you remove a constraint, you must name it. This is why you should always name constraints.
- If you change a column data type, the types must still match the referenced table. If `PRODUCT.V_CODE` no longer matches `VENDOR.V_CODE`, you get a referential integrity error.
- If the column already holds data, you can change its characteristics only if you do not change the data type.
- When you add a new column, do not add `NOT NULL`, unless you also give a default value.
- You may not drop:
  - an attribute that is part of a foreign key relationship;
  - the only attribute of a table.

## 7.19 Advanced data updates

- Arithmetic operators are useful in updates.
- Example: change prices by a percentage.

```sql
UPDATE PRODUCT
SET P_PRICE = P_PRICE * 1.10
WHERE V_CODE = 21344;
```

- You can also fill a new column from an existing column. Example: give `P_SALECODE` a value based on `P_INDATE`.

⚠️ If you do not write a `WHERE` condition, `UPDATE` changes **all rows** in the table.

## 7.20 Copy parts of tables

Create the new table structure first, then copy the rows. Column characteristics must match: you cannot copy a character attribute into a numeric column.

```sql
CREATE TABLE PART (
    P_CODE      CHAR(8),
    P_DESCRIPT  CHAR(35),
    P_PRICE     DECIMAL(8,2),
    V_CODE      INT
);

INSERT INTO PART (P_CODE, P_DESCRIPT, P_PRICE, V_CODE)
SELECT P_CODE, P_DESCRIPT, P_PRICE, V_CODE
FROM PRODUCT
WHERE P_PRICE > 50;
```

Or create and fill in one step:

```sql
CREATE TABLE PART AS
SELECT P_CODE, P_DESCRIPT, P_PRICE, V_CODE
FROM PRODUCT;
```

Warning: a table made from another table **does not copy the integrity rules**. In particular, it has no primary key. Add the PK and FKs with `ALTER TABLE`.

## 7.21 UPDATE and DELETE

```sql
UPDATE PRODUCT
SET P_PRICE = 15.99
WHERE P_CODE = '1546-QQ2';

DELETE FROM PRODUCT
WHERE P_CODE = '1546-QQ2';
```

⚠️ `DELETE` is a set-oriented command and `WHERE` is optional. Without `WHERE`, **all rows** are deleted.

## 7.22 Delete a table — DROP TABLE

```sql
DROP TABLE tablename;
```

- You can drop a table only if it is **not** the "one" side of a relationship.
- If you try, the RDBMS returns a foreign key integrity violation error.

## Chapter 7 — command cheat sheet

| Task | Command |
|---|---|
| Create database | `CREATE DATABASE name;` |
| Use database | `USE name;` |
| Show tables | `SHOW TABLES;` |
| Show columns | `DESCRIBE table;` |
| Create table | `CREATE TABLE ...` |
| Change table | `ALTER TABLE ... ADD / MODIFY / DROP` |
| Delete table | `DROP TABLE name;` |
| Create index | `CREATE [UNIQUE] INDEX ... ON table(col);` |
| Add row | `INSERT INTO table (cols) VALUES (...);` |
| Change rows | `UPDATE table SET col = value WHERE ...;` |
| Delete rows | `DELETE FROM table WHERE ...;` |
| Read rows | `SELECT cols FROM table WHERE ...;` |
| Sort | `ORDER BY col [ASC / DESC]` |
| Unique values | `SELECT DISTINCT col` |
| Group | `GROUP BY col HAVING condition` |
| Save / undo | `COMMIT;` / `ROLLBACK;` |

---

# Chapter 8 — Joining Database Tables

## 8.1 Why joins

- A join combines data from more than one table into a single result set.
- Joins use the relationship between tables: a PK in one table and the matching FK in the other.
- Joins are usually faster than subqueries.
- The `ON` clause gives the join condition.
- The `USING` clause works when the matching columns have the same name.
- Joins can also be used with `WHERE`, `GROUP BY`, subqueries and aggregate functions.

Sample tables used in the slides (`movies` and `members`):

**movies**

| id | title | category |
|---|---|---|
| 1 | ASSASSIN'S CREED: EMBERS | Animations |
| 2 | Real Steel(2012) | Animations |
| 3 | Alvin and the Chipmunks | Animations |
| 4 | The Adventures of Tin Tin | Animations |
| 5 | Safe (2012) | Action |
| 6 | Safe House(2012) | Action |
| 7 | GIA | 18+ |
| 8 | Deadline 2009 | 18+ |
| 9 | The Dirty Picture | 18+ |
| 10 | Marley and me | Romance |

**members**

| id | first_name | last_name | movie_id |
|---|---|---|---|
| 1 | Adam | Smith | 1 |
| 2 | Ravi | Kumar | 2 |
| 3 | Susan | Davidson | 5 |
| 4 | Jenny | Adrianna | 8 |
| 6 | Lee | Pong | 10 |

Notice: movies 3, 4, 6, 7 and 9 have no member. Every member points to a movie that exists.

```sql
CREATE TABLE MOVIES (
    ID       INT NOT NULL,
    TITLE    VARCHAR(40),
    CATEGORY VARCHAR(15),
    PRIMARY KEY (ID)
);

CREATE TABLE MEMBERS (
    ID         INT PRIMARY KEY,
    FIRST_NAME VARCHAR(20),
    LAST_NAME  VARCHAR(20),
    MOVIE_ID   INT,
    FOREIGN KEY (MOVIE_ID) REFERENCES MOVIES (ID)
);

INSERT INTO MOVIES VALUES
(1,  'ASSASSIN''S CREED: EMBERS', 'Animations'),
(2,  'Real Steel(2012)',          'Animations'),
(3,  'Alvin and the Chipmunks',   'Animations'),
(4,  'The Adventures of Tin Tin', 'Animations'),
(5,  'Safe (2012)',               'Action'),
(6,  'Safe House(2012)',          'Action'),
(7,  'GIA',                       '18+'),
(8,  'Deadline 2009',             '18+'),
(9,  'The Dirty Picture',         '18+'),
(10, 'Marley and me',             'Romance'),
(11, 'Matrix',                    'Action');

INSERT INTO MEMBERS VALUES
(1, 'Adam',  'Smith',    1),
(2, 'Ravi',  'Kumar',    2),
(3, 'Susan', 'Davidson', 5),
(4, 'Jenny', 'Adrianna', 8),
(6, 'Lee',   'Pong',     10);
```

## 8.2 CROSS JOIN

- The cross join is the simplest join.
- It matches **each row of one table to all rows of the other table**.
- It is also called the Cartesian product.
- Result size = rows in table A × rows in table B. Here: 10 × 5 = 50 rows.

```sql
SELECT * FROM movies CROSS JOIN members;
```

Every movie appears once for each member. A cross join is rarely useful alone. It is useful when you need every combination.

## 8.3 INNER JOIN

- The inner join returns only the rows from both tables that **satisfy the given condition**.
- Rows with no match on the other side are dropped.

Two ways to write it:

```sql
-- older style: comma + WHERE
SELECT members.first_name, members.last_name, movies.title
FROM members, movies
WHERE movies.id = members.movie_id;

-- modern style: JOIN ... ON
SELECT m.first_name, m.last_name, v.title
FROM members AS m
INNER JOIN movies AS v
    ON v.id = m.movie_id;
```

Result (5 rows):

| first_name | last_name | title |
|---|---|---|
| Adam | Smith | ASSASSIN'S CREED: EMBERS |
| Ravi | Kumar | Real Steel(2012) |
| Susan | Davidson | Safe (2012) |
| Jenny | Adrianna | Deadline(2009) |
| Lee | Pong | Marley and me |

Note: the old style without a join condition gives a cross join. Always write the condition.

**Using `USING`** when the column names are the same:

```sql
SELECT first_name, last_name, title
FROM members JOIN movies USING (id);
```

## 8.4 OUTER JOINs

- An outer join returns the matching rows **and** the rows with no match.
- Where no match is found, the unmatched side gets `NULL`.
- MySQL does not support `FULL OUTER JOIN` directly. Use `LEFT JOIN ... UNION ... RIGHT JOIN`.

## 8.4.1 LEFT JOIN (LEFT OUTER JOIN)

- Returns **all rows from the left table**, plus matches from the right table.
- If the right table has no match, the right columns show `NULL`.

```sql
SELECT A.title, B.first_name, B.last_name
FROM movies AS A
LEFT JOIN members AS B
    ON B.movie_id = A.id;
```

Result (10 rows):

| title | first_name | last_name |
|---|---|---|
| ASSASSIN'S CREED: EMBERS | Adam | Smith |
| Real Steel(2012) | Ravi | Kumar |
| Safe (2012) | Susan | Davidson |
| Deadline(2009) | Jenny | Adrianna |
| Marley and me | Lee | Pong |
| Alvin and the Chipmunks | NULL | NULL |
| The Adventures of Tin Tin | NULL | NULL |
| Safe House(2012) | NULL | NULL |
| GIA | NULL | NULL |
| The Dirty Picture | NULL | NULL |

So: left table = `movies`, and all 10 movies are kept.

## 8.4.2 RIGHT JOIN (RIGHT OUTER JOIN)

- Returns **all rows from the right table**, plus matches from the left table.
- If the left table has no match, the left columns show `NULL`.

```sql
SELECT A.first_name, A.last_name, B.title
FROM members AS A
RIGHT JOIN movies AS B
    ON B.id = A.movie_id;
```

The right table is `movies`, so all 10 movies appear. Members show `NULL` where no member rented that movie.

Rule of thumb: **the table you want to keep in full goes on the opposite side of the join name.** Keep `movies` in full → `RIGHT JOIN movies`. Keep `movies` in full with a left join → write `FROM movies LEFT JOIN members`.

## 8.5 NATURAL JOIN

- A natural join joins on **all columns that have the same name** in both tables.
- You do not write an `ON` condition.
- It removes the duplicate join column from the output.

```sql
SELECT first_name, last_name, title
FROM members NATURAL JOIN movies;
```

Warning: a natural join uses every same-named column. If both tables have `id` and `name`, both are used. Be careful.

## 8.6 Join summary

- Joins combine data from more than one table into one result set.
- Joins normally perform better than subqueries.
- **INNER JOIN** returns only rows that meet the criteria.
- **OUTER JOIN** also returns rows with no match, filled with `NULL`.
- Main join types: inner, left outer, right outer, cross.
- The common clause is `ON`. `USING` needs matching column names.
- Joins work with `GROUP BY`, `WHERE`, subqueries and aggregate functions.

### Which join do I need?

| Question | Join |
|---|---|
| All combinations of both tables | `CROSS JOIN` |
| Only rows with a match in both tables | `INNER JOIN` |
| All rows of the first table, matched where possible | `LEFT JOIN` |
| All rows of the second table, matched where possible | `RIGHT JOIN` |
| Match on all same-named columns | `NATURAL JOIN` |

## 8.7 Common join errors

- Forgetting the join condition → you get a cross join with too many rows.
- Joining on the wrong columns → wrong or empty result.
- Not using an alias when both tables have the same column name (for example `id`) → an "ambiguous column" error.
- Using `WHERE` on a column from the outer table after a `LEFT JOIN` → the outer join behaves like an inner join. Put that condition in the `ON` clause instead.

Example of the last error:

```sql
-- becomes like an inner join
SELECT A.title, B.first_name
FROM movies A LEFT JOIN members B ON B.movie_id = A.id
WHERE B.last_name = 'Smith';

-- keeps all movies
SELECT A.title, B.first_name
FROM movies A LEFT JOIN members B
  ON B.movie_id = A.id AND B.last_name = 'Smith';
```

---

# End-of-chapter practice questions

**Chapter 3**

1. Define relation, tuple, attribute, degree and cardinality.
2. Explain the difference between a primary key, a candidate key and a superkey.
3. State the entity integrity rule and the referential integrity rule.
4. Why is the foreign key important for redundancy control?
5. List four relational set operators and say what each returns.

**Chapter 4**

1. Give the symbol for an entity, a relationship and a weak entity.
2. What is the difference between a composite attribute and a multivalued attribute?
3. Explain strong versus weak relationship.
4. What does the cardinality `(0,N)` mean?
5. What is a recursive relationship? Give one example.

**Chapter 5**

1. What is the EER model? What does it add to the ER model?
2. Explain inheritance between a supertype and a subtype.
3. Give the four completeness/disjointness combinations and say what each means.
4. List four characteristics of a good primary key.
5. What is a fan trap? How do you fix it?

**Chapter 7**

1. Give three DDL commands and three DML commands.
2. Write the `CREATE TABLE` statement for a table with a PK, an FK and a `CHECK` constraint.
3. What is the difference between `WHERE` and `HAVING`?
4. What happens if you run `DELETE FROM PRODUCT;` with no `WHERE`?
5. Write a query that shows each vendor and the number of products it supplies, for vendors with more than 2 products.

**Chapter 8**

1. What is the difference between an inner join and a left join?
2. How many rows does a cross join of a 10-row table and a 5-row table return?
3. When do you use `USING` instead of `ON`?
4. What does `NULL` mean in an outer join result?
5. Write a left join that lists every movie with the member who rented it, including movies with no member.
