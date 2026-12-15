# CPS 3740 — Chapter 7 SQL Reference Table

🐬 = MySQL-specific note

## 1. Database & schema commands

| Code | Type | What it does | Example |
|---|---|---|---|
| `SHOW DATABASES` | — | Lists all databases | `SHOW DATABASES;` |
| `CREATE SCHEMA` / `CREATE DATABASE` | DDL | Creates a database (🐬 schema = database) | `CREATE SCHEMA pos;` |
| `DROP DATABASE` / `DROP SCHEMA` | DDL | Deletes a database and everything in it | `DROP DATABASE pos;` |
| `USE` | — | Selects the database to work in | `USE pos;` |
| `SHOW TABLES` | — | Lists tables in the current database | `SHOW TABLES;` |
| `DESCRIBE` | — | Shows a table's structure (columns, types, keys) | `DESCRIBE PRODUCT;` |

## 2. Data types

| Type | What it does | Example |
|---|---|---|
| `CHAR(L)` | Fixed-length string, 1–255 chars (padded) | `V_STATE CHAR(2)` |
| `VARCHAR(L)` | Variable-length string, 1–2,000 chars (textbook) | `P_DESCRIPT VARCHAR(35)` |
| `NUMBER(L,D)` | Numeric: L total digits, D after decimal point (not in MySQL) | `NUMBER(9,2)` → max 9999999.99 |
| `DECIMAL(L,D)` / `NUMERIC(L,D)` | 🐬 MySQL equivalent of NUMBER | `P_PRICE DECIMAL(8,2)` |
| `INT` / `INTEGER` | Whole numbers only | `V_CODE INTEGER` |
| `SMALLINT` | Small whole numbers only | `P_QOH SMALLINT` |
| `DATE` | Date value (🐬 `'YYYY-MM-DD'`) | `P_INDATE DATE` |

## 3. Table creation & constraints

| Code | What it does | Example |
|---|---|---|
| `CREATE TABLE` | Creates a table structure | `CREATE TABLE VENDOR (V_CODE INT, V_NAME VARCHAR(35));` |
| `PRIMARY KEY` | Unique + not null identifier (entity integrity); auto-creates unique index | `PRIMARY KEY (P_CODE)` |
| Composite `PRIMARY KEY` | PK made of 2+ columns | `PRIMARY KEY (INV_NUMBER, LINE_NUMBER)` |
| `FOREIGN KEY … REFERENCES` | Links to a parent table's PK (referential integrity); value must match a PK or be null | `FOREIGN KEY (V_CODE) REFERENCES VENDOR(V_CODE)` |
| `ON UPDATE CASCADE` | Change to parent PK automatically updates child FKs | `… REFERENCES VENDOR(V_CODE) ON UPDATE CASCADE` |
| `ON DELETE CASCADE` | Deleting parent row deletes matching child rows | `… REFERENCES INVOICE(INV_NUMBER) ON DELETE CASCADE` |
| `NOT NULL` | Column cannot be empty | `CUS_LNAME VARCHAR(15) NOT NULL` |
| `UNIQUE` | All values in the column(s) must be different | `V_CODE INT NOT NULL UNIQUE` |
| `DEFAULT` | Value used when none is given on insert | `CUS_AREACODE CHAR(3) DEFAULT '615'` |
| `CHECK` | Validates data against a condition on entry | `CHECK (CUS_AREACODE IN ('615','713','931'))` |
| `CONSTRAINT name` | Defines a named **table constraint** (can span columns, can be dropped by name) | `CONSTRAINT CUS_UI1 UNIQUE (CUS_LNAME, CUS_FNAME)` |
| Column constraint | Constraint written in the column definition | `V_CODE INT NOT NULL UNIQUE` |

## 4. Indexes

| Code | What it does | Example |
|---|---|---|
| `CREATE INDEX` | Ordered keys + pointers for faster lookup on one table | `CREATE INDEX P_INDATEX ON PRODUCT(P_INDATE);` |
| `CREATE UNIQUE INDEX` | Index that also blocks duplicate values | `CREATE UNIQUE INDEX P_CODEX ON PRODUCT(P_CODE);` |
| Composite index | Index on several columns | `CREATE INDEX INV_LINEX ON LINE(INV_NUMBER, LINE_NUMBER);` |
| `DESC` in index | Index sorted descending | `CREATE INDEX PROD_PRICEX ON PRODUCT(P_PRICE DESC);` |
| `DROP INDEX` | Deletes an index (🐬 needs `ON table`) | `DROP INDEX PROD_PRICEX ON PRODUCT;` |

## 5. Data manipulation (DML) & transactions

| Code | What it does | Example |
|---|---|---|
| `INSERT INTO … VALUES` | Adds a row (value for every column, in order) | `INSERT INTO VENDOR VALUES (21225,'Bryson, Inc.','Smithson','615','223-3234','TN','Y');` |
| `INSERT` with `NULL` | Inserts a null into an optional column | `INSERT INTO PRODUCT VALUES ('BRT-345','Titanium drill bit','2015-10-18',75,10,4.50,0.06,NULL);` |
| `INSERT` with column list | Fills only listed columns (rest null/default) | `INSERT INTO PRODUCT (P_CODE, P_DESCRIPT) VALUES ('BRT-345','Titanium drill bit');` |
| Multi-row `INSERT` | 🐬 Adds several rows at once | `INSERT INTO VENDOR VALUES (21225,…), (21226,…);` |
| `INSERT INTO … SELECT` | Copies rows from a query into a table | `INSERT INTO PART (PART_CODE, PART_PRICE) SELECT P_CODE, P_PRICE FROM PRODUCT;` |
| `SELECT … FROM` | Retrieves columns from a table | `SELECT P_CODE, P_PRICE FROM PRODUCT;` |
| `*` | Wildcard: all columns | `SELECT * FROM PRODUCT;` |
| `UPDATE … SET … WHERE` | Changes values in matching rows (⚠️ no WHERE = all rows) | `UPDATE PRODUCT SET P_PRICE = 17.99 WHERE P_CODE = '13-Q2/P2';` |
| `DELETE FROM … WHERE` | Deletes matching rows (⚠️ no WHERE = all rows; structure stays) | `DELETE FROM PRODUCT WHERE P_CODE = 'BRT-345';` |
| `START TRANSACTION` | 🐬 Begins a transaction (turns off autocommit until COMMIT/ROLLBACK) | `START TRANSACTION;` |
| `SET autocommit = 0` | 🐬 Turns off autocommit for the session | `SET autocommit = 0;` |
| `COMMIT` | Permanently saves all changes since last COMMIT | `COMMIT;` |
| `ROLLBACK` | Undoes all uncommitted changes since last COMMIT | `ROLLBACK;` |

## 6. Comparison operators

| Operator | What it does | Example |
|---|---|---|
| `=` | Equal to | `WHERE V_CODE = 21344` |
| `<` | Less than | `WHERE V_CODE < 21226` |
| `<=` | Less than or equal to | `WHERE P_PRICE <= 10` |
| `>` | Greater than | `WHERE P_QOH > 20` |
| `>=` | Greater than or equal to | `WHERE P_INDATE >= '2010-01-20'` |
| `<>` / `!=` | Not equal to | `WHERE V_CODE <> 21344` |
| On strings | Compares ASCII codes left to right (`'5' > '44'` is TRUE) | `WHERE P_CODE < '1558-QW1'` |
| On dates | Compares dates chronologically | `WHERE P_INDATE >= '2010-01-20'` |

## 7. Arithmetic operators (precedence: `()` → `^` → `* /` → `+ -`, left to right)

| Operator | What it does | Example |
|---|---|---|
| `+` | Add | `UPDATE PRODUCT SET P_QOH = P_QOH + 20 WHERE P_CODE = '2232/QWE';` |
| `-` | Subtract | `SELECT P_QOH - P_MIN AS SPARE FROM PRODUCT;` |
| `*` | Multiply | `SELECT P_QOH * P_PRICE AS TOTVALUE FROM PRODUCT;` |
| `/` | Divide | `SELECT P_PRICE / 2 AS HALFPRICE FROM PRODUCT;` |
| `^` | Raise to power (textbook; 🐬 use `POWER(x,y)`) | `SELECT POWER(2,3);` → 8 |
| `( )` | Force evaluation order | `(8 + 2) * 5` → 50 vs `8 + 2 * 5` → 18 |

## 8. Logical operators (precedence: NOT → AND → OR)

| Operator | What it does | Example |
|---|---|---|
| `AND` | True only if **all** conditions true | `WHERE P_PRICE < 50 AND P_INDATE > '2010-01-15'` |
| `OR` | True if **any** condition true | `WHERE V_CODE = 21344 OR V_CODE = 24288` |
| `NOT` | Negates a condition | `WHERE NOT (V_CODE = 21344)` |

## 9. Special operators

| Operator | What it does | Example |
|---|---|---|
| `BETWEEN … AND …` | Value within a range, **inclusive**, low value first | `WHERE P_PRICE BETWEEN 50.00 AND 100.00` |
| `IS NULL` | Value is null (never use `= NULL`) | `WHERE V_CODE IS NULL` |
| `IS NOT NULL` | Value is not null | `WHERE V_CODE IS NOT NULL` |
| `LIKE` | Matches a string pattern | `WHERE V_CONTACT LIKE 'Smith%'` |
| `NOT LIKE` | Does not match pattern | `WHERE V_CONTACT NOT LIKE 'Smith%'` |
| `%` | LIKE wildcard: any number of characters (incl. zero) | `'J%'` → Johnson, Jones, July |
| `_` | LIKE wildcard: exactly one character | `'_o_es'` → Jones, Cones, totes |
| `IN (list)` | Matches any value in a list | `WHERE V_CODE IN (21344, 24288)` |
| `IN (subquery)` | Matches any value returned by a subquery | `WHERE V_CODE IN (SELECT V_CODE FROM PRODUCT)` |
| `EXISTS` | True if the subquery returns ≥ 1 row | `SELECT * FROM VENDOR WHERE EXISTS (SELECT * FROM PRODUCT WHERE P_QOH <= P_MIN);` |

## 10. Computed columns & aliases

| Code | What it does | Example |
|---|---|---|
| Computed column | Value calculated from other columns, not stored | `SELECT P_QOH * P_PRICE FROM PRODUCT;` |
| `AS` (column alias) | Renames an output column | `SELECT P_QOH * P_PRICE AS TOTVALUE FROM PRODUCT;` |
| Date arithmetic | Adds days to a date (textbook: `P_INDATE + 90`) | 🐬 `SELECT DATE_ADD(P_INDATE, INTERVAL 90 DAY) AS EXPDATE FROM PRODUCT;` |
| Table alias | Short name for a table (used in joins) | `FROM PRODUCT P JOIN VENDOR V ON P.V_CODE = V.V_CODE` |

## 11. ALTER TABLE & other DDL

| Code | What it does | Example |
|---|---|---|
| `ALTER TABLE … ADD` | Adds a column (don't use NOT NULL) | `ALTER TABLE PRODUCT ADD P_SALECODE CHAR(1);` |
| `ALTER TABLE … MODIFY` | Changes a column's type/characteristics (fails if it breaks an FK match) | `ALTER TABLE PRODUCT MODIFY P_PRICE DECIMAL(9,2);` |
| `ALTER TABLE … DROP COLUMN` | Deletes a column (not if in an FK or the only column) | `ALTER TABLE VENDOR DROP COLUMN V_ORDER;` |
| `ALTER TABLE … ADD PRIMARY KEY` | Adds a PK | `ALTER TABLE PART ADD PRIMARY KEY (PART_CODE);` |
| `ALTER TABLE … ADD FOREIGN KEY` | Adds an FK | `ALTER TABLE PART ADD FOREIGN KEY (V_CODE) REFERENCES VENDOR(V_CODE);` |
| `ALTER TABLE … ADD CONSTRAINT` | Adds a named table constraint | `ALTER TABLE CUSTOMER ADD CONSTRAINT CUS_CK1 CHECK (CUS_BALANCE >= 0);` |
| `ALTER TABLE … DROP PRIMARY KEY` | Removes the PK | `ALTER TABLE PART DROP PRIMARY KEY;` |
| `ALTER TABLE … DROP CONSTRAINT` | Removes a named constraint (🐬 for FK: `DROP FOREIGN KEY name`) | `ALTER TABLE CUSTOMER DROP CONSTRAINT CUS_CK1;` |
| `CREATE TABLE … AS SELECT` | Creates + fills a new table from a query (no PK copied) | `CREATE TABLE PART AS SELECT P_CODE AS PART_CODE, P_PRICE AS PART_PRICE FROM PRODUCT;` |
| `DROP TABLE` | Deletes table + data (not if it's the "1" side of a relationship) | `DROP TABLE PART;` |

## 12. Additional SELECT keywords

| Code | What it does | Example |
|---|---|---|
| `WHERE` | Filters individual rows | `SELECT * FROM PRODUCT WHERE P_PRICE <= 10;` |
| `ORDER BY` | Sorts output (default ASC) | `SELECT P_CODE FROM PRODUCT ORDER BY P_PRICE;` |
| `ASC` | Ascending order (default) | `ORDER BY P_PRICE ASC` |
| `DESC` | Descending order | `ORDER BY P_PRICE DESC` |
| Cascading order | Sort by several columns in turn | `ORDER BY EMP_LNAME, EMP_FNAME, EMP_INITIAL` |
| `DISTINCT` | Lists only unique values (combination if several columns) | `SELECT DISTINCT V_CODE FROM PRODUCT;` |
| `GROUP BY` | Groups rows for aggregates; non-aggregate SELECT columns must be listed | `SELECT P_SALECODE, AVG(P_PRICE) FROM PRODUCT GROUP BY P_SALECODE;` |
| `HAVING` | Filters **groups** (can use aggregates; WHERE can't) | `… GROUP BY V_CODE HAVING AVG(P_PRICE) < 10;` |
| Nested query (subquery) | Inner query runs first, result used by outer query | `SELECT P_CODE FROM PRODUCT WHERE P_PRICE = (SELECT MAX(P_PRICE) FROM PRODUCT);` |
| `JOIN … ON` | Combines tables on FK = PK | `SELECT P.P_CODE, V.V_NAME FROM PRODUCT P JOIN VENDOR V ON P.V_CODE = V.V_CODE;` |

## 13. Aggregate functions

| Function | What it does | Example |
|---|---|---|
| `COUNT(col)` | Counts **non-null** values | `SELECT COUNT(V_CODE) FROM PRODUCT;` |
| `COUNT(DISTINCT col)` | Counts different non-null values | `SELECT COUNT(DISTINCT V_CODE) FROM PRODUCT;` |
| `COUNT(*)` | Counts **all rows** incl. nulls | `SELECT COUNT(*) FROM PRODUCT;` |
| `MAX(col)` | Highest value | `SELECT MAX(P_PRICE) AS MAXPRICE FROM PRODUCT;` |
| `MIN(col)` | Lowest value | `SELECT MIN(P_PRICE) AS MINPRICE FROM PRODUCT;` |
| `SUM(col)` | Total (ignores nulls) | `SELECT SUM(P_QOH * P_PRICE) AS TOTVALUE FROM PRODUCT;` |
| `AVG(col)` | Average (ignores nulls) | `SELECT AVG(P_PRICE) FROM PRODUCT;` |

## Clause order

- **Write:** `SELECT → FROM → WHERE → GROUP BY → HAVING → ORDER BY`
- **Executed:** `FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY`
