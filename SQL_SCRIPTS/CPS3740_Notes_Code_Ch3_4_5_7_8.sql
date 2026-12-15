-- ============================================================
-- CPS3740 - Code examples for Chapters 3, 4, 5, 7, 8
-- Target: MySQL 8.x
-- Run:    mysql -u root < CPS3740_Notes_Code_Ch3_4_5_7_8.sql
-- This script drops and recreates the database cps3740_notes.
-- ============================================================

DROP DATABASE IF EXISTS cps3740_notes;
CREATE DATABASE cps3740_notes;
USE cps3740_notes;


-- ============================================================
-- CHAPTER 3 - RELATIONAL MODEL
-- ============================================================

-- 3.1 Two tables with a 1:M relationship (one vendor -> many products).
--     V_CODE is the PK in VENDOR and the FK in PRODUCT.

CREATE TABLE VENDOR (
    V_CODE     INT          NOT NULL,
    V_NAME     VARCHAR(35)  NOT NULL,
    V_CONTACT  VARCHAR(15),
    V_AREACODE CHAR(3),
    V_PHONE    CHAR(8),
    V_STATE    CHAR(2),
    V_ORDER    CHAR(1),
    PRIMARY KEY (V_CODE)
);

CREATE TABLE PRODUCT (
    P_CODE      VARCHAR(10)   NOT NULL,
    P_DESCRIPT  VARCHAR(35)   NOT NULL,
    P_INDATE    DATE          NOT NULL,
    P_QOH       SMALLINT      NOT NULL,
    P_MIN       SMALLINT      NOT NULL,
    P_PRICE     DECIMAL(8,2)  NOT NULL,
    P_DISCOUNT  DECIMAL(4,2)  NOT NULL DEFAULT 0,
    V_CODE      INT,
    PRIMARY KEY (P_CODE),
    FOREIGN KEY (V_CODE) REFERENCES VENDOR (V_CODE)
        ON UPDATE CASCADE
);

-- Referential integrity: insert the "one" side first.
INSERT INTO VENDOR VALUES
(21225, 'Bryson, Inc.',    'Smithson', '615', '223-3234', 'TN', 'Y'),
(21226, 'SuperLoo, Inc.',  'Flushing', '904', '215-8995', 'FL', 'N'),
(21231, 'D&E Supply',      'Singh',    '615', '228-3245', 'TN', 'Y'),
(21344, 'Gomez Bros.',     'Ortega',   '615', '889-2546', 'KY', 'N');

INSERT INTO PRODUCT VALUES
('11QER/31', 'Power painter, 15 psi., 3-nozzle', '2026-11-03',  8,  5, 109.99, 0.00, 21225),
('13-Q2/P2', '7.25-in. pwr. saw blade',          '2026-11-15', 32, 15,  14.99, 0.05, 21225),
('14-Q1/L3', '9.00-in. pwr. saw blade',          '2026-10-20', 18, 12,  17.49, 0.00, 21231),
('1546-QQ2', 'Hrd. cloth, 1/4-in., 2-1/2-in.',   '2026-11-22', 15,  8,  39.95, 0.05, 21344),
('1558-QW1', 'Hrd. cloth, 1/2-in., 3-in.',       '2026-11-05', 23,  5,  43.99, 0.00, 21231),
('23114-AA', 'Wood screws, 2-in., 12-pack',      '2026-12-01', 12,  8,   8.00, 0.00, NULL);

-- Entity integrity: this fails, the PK must be unique.
-- INSERT INTO VENDOR VALUES (21225, 'Copy', 'X', '615', '000-0000', 'TN', 'Y');

-- Referential integrity: this fails, vendor 99999 does not exist.
-- INSERT INTO PRODUCT VALUES ('X1','Test','2026-12-01',1,1,1.00,0,99999);

-- 3.2 Check the keys and the relationship.
SELECT * FROM VENDOR;
SELECT * FROM PRODUCT;

SELECT P_CODE, P_DESCRIPT, V_NAME
FROM PRODUCT JOIN VENDOR ON PRODUCT.V_CODE = VENDOR.V_CODE;

-- 3.3 Relational set operators.
--     Two small tables so the result is easy to see.

CREATE TABLE STUDENT_A (
    STU_NUM CHAR(6) PRIMARY KEY,
    STU_LNAME VARCHAR(15) NOT NULL
);

CREATE TABLE STUDENT_B (
    STU_NUM CHAR(6) PRIMARY KEY,
    STU_LNAME VARCHAR(15) NOT NULL
);

INSERT INTO STUDENT_A VALUES ('101', 'Smith'), ('102', 'Jones'), ('103', 'Lee');
INSERT INTO STUDENT_B VALUES ('103', 'Lee'), ('104', 'Brown');

-- UNION: all rows from both tables, duplicates removed
SELECT STU_NUM FROM STUDENT_A
UNION
SELECT STU_NUM FROM STUDENT_B;

-- INTERSECT: rows in both tables.
-- MySQL 8.0.31 and later:  SELECT ... INTERSECT SELECT ...
SELECT STU_NUM FROM STUDENT_A
WHERE STU_NUM IN (SELECT STU_NUM FROM STUDENT_B);

-- DIFFERENCE (EXCEPT): rows in A that are not in B.
-- MySQL 8.0.31 and later:  SELECT ... EXCEPT SELECT ...
SELECT STU_NUM FROM STUDENT_A
WHERE STU_NUM NOT IN (SELECT STU_NUM FROM STUDENT_B);

-- PRODUCT (Cartesian product): 3 x 2 = 6 rows
SELECT A.STU_NUM AS A_NUM, B.STU_NUM AS B_NUM
FROM STUDENT_A AS A CROSS JOIN STUDENT_B AS B;

-- PROJECT: choose columns only
SELECT STU_LNAME FROM STUDENT_A;

-- SELECT (restrict): choose rows only
SELECT * FROM STUDENT_A WHERE STU_NUM = '102';

-- 3.4 Indexes make searches faster.
CREATE INDEX P_INDATEX ON PRODUCT (P_INDATE);
CREATE UNIQUE INDEX P_CODEX ON PRODUCT (P_CODE);
SHOW INDEX FROM PRODUCT;

-- 3.5 Data redundancy: the vendor name is stored once in VENDOR.
--     PRODUCT holds only the V_CODE. This avoids update anomalies.
SELECT P_CODE, P_DESCRIPT, V_CODE FROM PRODUCT;


-- ============================================================
-- CHAPTER 4 - ER MODEL TO TABLES
-- ============================================================

-- 4.1 Strong entity with a simple PK.
--     Composite attribute ADDRESS is split into simple attributes.

CREATE TABLE STUDENT (
    STU_NUM      CHAR(6)     NOT NULL,
    STU_LNAME    VARCHAR(15) NOT NULL,
    STU_FNAME    VARCHAR(15) NOT NULL,
    STU_DOB      DATE,
    STU_STREET   VARCHAR(30),
    STU_CITY     VARCHAR(20),
    STU_STATE    CHAR(2),
    STU_ZIP      CHAR(5),
    DEPT_CODE    CHAR(4),
    PRIMARY KEY (STU_NUM)
);

-- 4.2 Entity with a composite identifier (INV_NUM + LINE_NUM).
--     LINE is a weak entity of INVOICE, so the PK of the parent is part of its PK.

CREATE TABLE INVOICE (
    INV_NUM   INT  NOT NULL,
    INV_DATE  DATE NOT NULL,
    CUST_NUM  INT,
    PRIMARY KEY (INV_NUM)
);

CREATE TABLE LINE (
    INV_NUM   INT          NOT NULL,
    LINE_NUM  SMALLINT     NOT NULL,
    LINE_UNITS SMALLINT    NOT NULL,
    LINE_PRICE DECIMAL(8,2) NOT NULL,
    PRIMARY KEY (INV_NUM, LINE_NUM),
    FOREIGN KEY (INV_NUM) REFERENCES INVOICE (INV_NUM)
        ON DELETE CASCADE
);

-- 4.3 Weak (non-identifying) relationship:
--     the FK is in the child table but it is not part of the child PK.

CREATE TABLE COURSE (
    CRS_CODE  CHAR(6)     NOT NULL,
    CRS_TITLE VARCHAR(30) NOT NULL,
    PRIMARY KEY (CRS_CODE)
);

CREATE TABLE CLASS (
    CLASS_CODE CHAR(5) NOT NULL,
    CRS_CODE   CHAR(6) NOT NULL,
    CLASS_TIME VARCHAR(20),
    PRIMARY KEY (CLASS_CODE),
    FOREIGN KEY (CRS_CODE) REFERENCES COURSE (CRS_CODE)
);

-- 4.4 Multivalued attribute (many phone numbers per student).
--     Implemented as a new table, not as STU_PHONE1, STU_PHONE2, ...

CREATE TABLE STU_PHONE (
    STU_NUM  CHAR(6) NOT NULL,
    PHONE_NO CHAR(12) NOT NULL,
    PHONE_TYPE CHAR(4) DEFAULT 'HOME',
    PRIMARY KEY (STU_NUM, PHONE_NO),
    FOREIGN KEY (STU_NUM) REFERENCES STUDENT (STU_NUM)
        ON DELETE CASCADE
);

-- 4.5 M:N relationship STUDENT - CLASS, broken into 1:M + 1:M.
--     ENROLL is the composite (bridge) entity.

CREATE TABLE ENROLL (
    STU_NUM    CHAR(6)  NOT NULL,
    CLASS_CODE CHAR(5)  NOT NULL,
    ENROLL_GRADE CHAR(2),
    PRIMARY KEY (STU_NUM, CLASS_CODE),
    FOREIGN KEY (STU_NUM)    REFERENCES STUDENT (STU_NUM),
    FOREIGN KEY (CLASS_CODE) REFERENCES CLASS    (CLASS_CODE)
);

-- 4.6 Derived attribute: do not store it, calculate it in the query.
INSERT INTO STUDENT VALUES
('101', 'Smith',  'Adam',  '2003-04-12', '10 Main St', 'Bowling Green', 'KY', '42101', 'CIS'),
('102', 'Jones',  'Susan', '2001-08-30', '22 Oak Ave', 'Nashville',     'TN', '37201', 'CIS');

SELECT STU_NUM, STU_LNAME,
       TIMESTAMPDIFF(YEAR, STU_DOB, CURDATE()) AS STU_AGE
FROM STUDENT;


-- ============================================================
-- CHAPTER 5 - EER MODEL TO TABLES
-- ============================================================

-- 5.1 Supertype and subtypes.
--     EMPLOYEE is the supertype. PILOT and CREW are subtypes.
--     EMP_TYPE is the subtype discriminator.
--     Each subtype shares the PK of the supertype, so the link is 1:1.

CREATE TABLE EMPLOYEE (
    EMP_NUM       INT         NOT NULL,
    EMP_LNAME     VARCHAR(15) NOT NULL,
    EMP_FNAME     VARCHAR(15) NOT NULL,
    EMP_HIRE_DATE DATE        NOT NULL,
    EMP_TYPE      CHAR(1)     NOT NULL,
    PRIMARY KEY (EMP_NUM),
    CONSTRAINT CHK_EMP_TYPE CHECK (EMP_TYPE IN ('P', 'C'))
);

CREATE TABLE PILOT (
    EMP_NUM       INT         NOT NULL,
    PIL_LICENSE   VARCHAR(15) NOT NULL,
    PIL_MED_TYPE  CHAR(3),
    PIL_MED_DATE  DATE,
    PRIMARY KEY (EMP_NUM),
    FOREIGN KEY (EMP_NUM) REFERENCES EMPLOYEE (EMP_NUM)
        ON DELETE CASCADE
);

CREATE TABLE CREW (
    EMP_NUM       INT         NOT NULL,
    CREW_POSITION VARCHAR(20) NOT NULL,
    PRIMARY KEY (EMP_NUM),
    FOREIGN KEY (EMP_NUM) REFERENCES EMPLOYEE (EMP_NUM)
        ON DELETE CASCADE
);

INSERT INTO EMPLOYEE VALUES
(100, 'Brown', 'Ann',  '2019-05-01', 'P'),
(101, 'Green', 'Tom',  '2021-02-15', 'C');

INSERT INTO PILOT  VALUES (100, 'ATPL-2211', '1st', '2026-06-01');
INSERT INTO CREW   VALUES (101, 'Flight attendant');

-- Join the supertype and a subtype to see all the data.
SELECT E.EMP_NUM, E.EMP_LNAME, E.EMP_TYPE, P.PIL_LICENSE
FROM EMPLOYEE AS E
JOIN PILOT    AS P ON P.EMP_NUM = E.EMP_NUM;

-- 5.2 Surrogate key: the DBMS makes the value, it has no real-world meaning.
CREATE TABLE CUSTOMER (
    CUST_ID   INT          NOT NULL AUTO_INCREMENT,
    CUST_NAME VARCHAR(35)  NOT NULL,
    CUST_CITY VARCHAR(20),
    PRIMARY KEY (CUST_ID)
);

INSERT INTO CUSTOMER (CUST_NAME, CUST_CITY) VALUES ('Amoire', 'Bowling Green');
INSERT INTO CUSTOMER (CUST_NAME, CUST_CITY) VALUES ('Wardrobe Co', 'Nashville');
SELECT * FROM CUSTOMER;

-- 5.3 Time-variant data: keep the history of price changes.
CREATE TABLE PRICE_HISTORY (
    P_CODE         VARCHAR(10)  NOT NULL,
    PRICE_START    DATE         NOT NULL,
    PRICE_END      DATE,
    P_PRICE        DECIMAL(8,2) NOT NULL,
    PRIMARY KEY (P_CODE, PRICE_START),
    FOREIGN KEY (P_CODE) REFERENCES PRODUCT (P_CODE)
        ON DELETE CASCADE
);

INSERT INTO PRICE_HISTORY VALUES
('11QER/31', '2026-01-01', '2026-11-02', 104.99),
('11QER/31', '2026-11-03', NULL,         109.99);

SELECT * FROM PRICE_HISTORY WHERE P_CODE = '11QER/31';

-- 5.4 Fan trap check: one entity in two 1:M relationships.
--     DEPT -> EMPLOYEE and DEPT -> PROJECT is fine.
--     A trap appears when you read EMPLOYEE -> PROJECT from that model.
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


-- ============================================================
-- CHAPTER 7 - SQL
-- ============================================================

-- 7.1 DDL: create the rest of the sample tables.
CREATE TABLE CUSTOMER_ORDER (
    ORD_NUM    INT           NOT NULL,
    ORD_DATE   DATE          NOT NULL,
    CUST_ID    INT           NOT NULL,
    ORD_TOTAL  DECIMAL(10,2) NOT NULL DEFAULT 0,
    PRIMARY KEY (ORD_NUM),
    FOREIGN KEY (CUST_ID) REFERENCES CUSTOMER (CUST_ID)
);

-- 7.2 DML: INSERT
INSERT INTO CUSTOMER_ORDER (ORD_NUM, ORD_DATE, CUST_ID, ORD_TOTAL)
VALUES (1001, '2026-11-30', 1, 250.00),
       (1002, '2026-12-01', 2, 120.50);

-- VALUES rules: strings and dates in apostrophes, numbers without.

-- 7.3 COMMIT and ROLLBACK
START TRANSACTION;
UPDATE CUSTOMER_ORDER SET ORD_TOTAL = ORD_TOTAL * 0.90 WHERE ORD_NUM = 1001;
SELECT ORD_NUM, ORD_TOTAL FROM CUSTOMER_ORDER WHERE ORD_NUM = 1001;
ROLLBACK;
SELECT ORD_NUM, ORD_TOTAL FROM CUSTOMER_ORDER WHERE ORD_NUM = 1001;

-- 7.4 SELECT: all columns, chosen columns
SELECT * FROM PRODUCT;
SELECT P_CODE, P_DESCRIPT, P_PRICE FROM PRODUCT;

-- 7.5 WHERE with comparison operators
SELECT P_DESCRIPT, P_INDATE, P_PRICE, V_CODE
FROM PRODUCT
WHERE V_CODE < 21227;

SELECT P_DESCRIPT, P_QOH, P_MIN, P_PRICE
FROM PRODUCT
WHERE P_PRICE <= 20;

-- Comparison on character data: left to right, ASCII order
SELECT P_CODE, P_DESCRIPT
FROM PRODUCT
WHERE P_CODE < '1558-QW1';

-- Comparison on dates
SELECT P_DESCRIPT, P_INDATE
FROM PRODUCT
WHERE P_INDATE >= '2026-11-15';

-- 7.6 Computed column and alias
SELECT P_CODE, P_QOH, P_PRICE,
       P_QOH * P_PRICE        AS LINE_VALUE,
       P_QOH * P_PRICE * 0.10 AS DISCOUNT_AMT
FROM PRODUCT;

-- Rule of precedence: 2 + 3 * 4 = 14, (2 + 3) * 4 = 20
SELECT 2 + 3 * 4 AS NO_PARENS, (2 + 3) * 4 AS WITH_PARENS;

-- 7.7 Logical operators AND, OR, NOT
SELECT P_CODE, P_PRICE, V_CODE
FROM PRODUCT
WHERE V_CODE = 21225 AND P_PRICE > 15;

SELECT P_CODE, P_PRICE, V_CODE
FROM PRODUCT
WHERE V_CODE = 21225 OR V_CODE = 21231;

SELECT P_CODE, V_CODE
FROM PRODUCT
WHERE NOT (V_CODE = 21225);

-- 7.8 Special operators
SELECT P_CODE, P_PRICE
FROM PRODUCT
WHERE P_PRICE BETWEEN 10 AND 45;

SELECT P_CODE, V_CODE
FROM PRODUCT
WHERE V_CODE IS NULL;

SELECT P_CODE, P_DESCRIPT
FROM PRODUCT
WHERE P_DESCRIPT LIKE '%saw%';

SELECT P_CODE, P_DESCRIPT
FROM PRODUCT
WHERE P_DESCRIPT LIKE '_rd.%';

SELECT P_CODE, V_CODE
FROM PRODUCT
WHERE V_CODE IN (21225, 21344);

SELECT P_CODE, P_PRICE
FROM PRODUCT
WHERE EXISTS (SELECT 1 FROM VENDOR WHERE VENDOR.V_CODE = PRODUCT.V_CODE
              AND V_STATE = 'TN');

-- 7.9 ORDER BY (default ascending) and cascading order
SELECT P_CODE, P_PRICE
FROM PRODUCT
ORDER BY P_PRICE DESC;

SELECT V_CODE, P_CODE, P_PRICE
FROM PRODUCT
ORDER BY V_CODE, P_PRICE DESC;

-- 7.10 DISTINCT
SELECT DISTINCT V_CODE FROM PRODUCT;

-- 7.11 Aggregate functions
SELECT COUNT(*)                  AS ROW_COUNT FROM PRODUCT;
SELECT COUNT(V_CODE)             AS VENDORS_WITH_ROWS FROM PRODUCT;
SELECT COUNT(DISTINCT V_CODE)    AS DIFFERENT_VENDORS FROM PRODUCT;
SELECT MIN(P_PRICE) AS LOWEST, MAX(P_PRICE) AS HIGHEST FROM PRODUCT;
SELECT SUM(P_QOH * P_PRICE)      AS TOTAL_INVENTORY_VALUE FROM PRODUCT;
SELECT AVG(P_PRICE)              AS AVG_PRICE FROM PRODUCT;

-- Nested query: inner query runs first
SELECT P_CODE, P_DESCRIPT, P_PRICE
FROM PRODUCT
WHERE P_PRICE = (SELECT MAX(P_PRICE) FROM PRODUCT);

-- 7.12 GROUP BY and HAVING
SELECT V_CODE, COUNT(*) AS PROD_COUNT, SUM(P_QOH) AS TOTAL_QOH
FROM PRODUCT
GROUP BY V_CODE;

SELECT V_CODE, COUNT(*) AS PROD_COUNT
FROM PRODUCT
GROUP BY V_CODE
HAVING COUNT(*) > 1;

-- 7.13 UPDATE. Without WHERE, every row changes.
UPDATE PRODUCT
SET P_PRICE = P_PRICE * 1.10
WHERE V_CODE = 21344;

UPDATE PRODUCT
SET P_DISCOUNT = 0.10
WHERE P_PRICE > 40;

-- 7.14 DELETE. Without WHERE, every row is removed.
DELETE FROM PRODUCT WHERE P_CODE = '23114-AA';

-- 7.15 ALTER TABLE: ADD, MODIFY, DROP
ALTER TABLE PRODUCT ADD COLUMN P_SALECODE CHAR(2);

ALTER TABLE PRODUCT MODIFY COLUMN P_DESCRIPT VARCHAR(50) NOT NULL;

ALTER TABLE PRODUCT ADD CONSTRAINT CHK_P_PRICE CHECK (P_PRICE > 0);

ALTER TABLE PRODUCT DROP COLUMN P_SALECODE;

-- 7.16 Advanced update: fill a new column from an existing column
ALTER TABLE PRODUCT ADD COLUMN P_SALECODE CHAR(2);

UPDATE PRODUCT
SET P_SALECODE = CASE
    WHEN P_INDATE < '2026-11-10' THEN '1'
    WHEN P_INDATE < '2026-11-20' THEN '2'
    ELSE '3'
END;

SELECT P_CODE, P_INDATE, P_SALECODE FROM PRODUCT;

ALTER TABLE PRODUCT DROP COLUMN P_SALECODE;

-- 7.17 Copy part of a table: create the structure, then INSERT ... SELECT
CREATE TABLE PART (
    P_CODE     VARCHAR(10)  NOT NULL,
    P_DESCRIPT VARCHAR(50)  NOT NULL,
    P_PRICE    DECIMAL(8,2) NOT NULL,
    V_CODE     INT,
    PRIMARY KEY (P_CODE)
);

INSERT INTO PART (P_CODE, P_DESCRIPT, P_PRICE, V_CODE)
SELECT P_CODE, P_DESCRIPT, P_PRICE, V_CODE
FROM PRODUCT
WHERE P_PRICE > 40;

SELECT * FROM PART;

-- Copy and create in one step. No PK and no FK are copied.
CREATE TABLE PART2 AS
SELECT P_CODE, P_DESCRIPT, P_PRICE, V_CODE FROM PRODUCT;

SELECT * FROM PART2;
SHOW CREATE TABLE PART2;

-- 7.18 DROP TABLE. Drop the child table first.
DROP TABLE PART2;
DROP TABLE PART;

-- 7.19 Transaction commands
COMMIT;


-- ============================================================
-- CHAPTER 8 - JOINS
-- ============================================================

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

-- 8.1 CROSS JOIN: 11 x 5 = 55 rows
SELECT * FROM MOVIES CROSS JOIN MEMBERS;

SELECT COUNT(*) AS CROSS_ROWS FROM MOVIES CROSS JOIN MEMBERS;

-- 8.2 INNER JOIN, older style: comma plus WHERE
SELECT MEMBERS.FIRST_NAME, MEMBERS.LAST_NAME, MOVIES.TITLE
FROM MEMBERS, MOVIES
WHERE MOVIES.ID = MEMBERS.MOVIE_ID;

-- 8.2 INNER JOIN, modern style
SELECT M.FIRST_NAME, M.LAST_NAME, V.TITLE
FROM MEMBERS AS M
INNER JOIN MOVIES AS V ON V.ID = M.MOVIE_ID;

-- 8.3 JOIN with USING when both columns have the same name
SELECT FIRST_NAME, LAST_NAME, TITLE
FROM MEMBERS JOIN MOVIES USING (ID);

-- 8.4 LEFT JOIN: all movies, plus members where they exist
SELECT A.TITLE, B.FIRST_NAME, B.LAST_NAME
FROM MOVIES AS A
LEFT JOIN MEMBERS AS B ON B.MOVIE_ID = A.ID;

-- 8.5 RIGHT JOIN: all movies, matched from the right side
SELECT A.FIRST_NAME, A.LAST_NAME, B.TITLE
FROM MEMBERS AS A
RIGHT JOIN MOVIES AS B ON B.ID = A.MOVIE_ID;

-- 8.6 NATURAL JOIN: joins on every column that has the same name (ID)
SELECT FIRST_NAME, LAST_NAME, TITLE
FROM MEMBERS NATURAL JOIN MOVIES;

-- 8.7 Join with GROUP BY: how many members rented each category
SELECT V.CATEGORY, COUNT(M.ID) AS RENTALS
FROM MOVIES AS V
LEFT JOIN MEMBERS AS M ON M.MOVIE_ID = V.ID
GROUP BY V.CATEGORY
ORDER BY RENTALS DESC;

-- 8.8 Join with a filter in the ON clause keeps all left rows
SELECT A.TITLE, B.FIRST_NAME, B.LAST_NAME
FROM MOVIES AS A
LEFT JOIN MEMBERS AS B
    ON B.MOVIE_ID = A.ID AND B.LAST_NAME = 'Smith';

-- 8.9 Same filter in WHERE turns the outer join into an inner join
SELECT A.TITLE, B.FIRST_NAME, B.LAST_NAME
FROM MOVIES AS A
LEFT JOIN MEMBERS AS B ON B.MOVIE_ID = A.ID
WHERE B.LAST_NAME = 'Smith';

-- ============================================================
-- End of script
-- ============================================================
