CREATE TABLE Company (
name VARCHAR2(20) PRIMARY KEY
);

CREATE TABLE Sales (
id NUMBER PRIMARY KEY,
seller VARCHAR2(20) NOT NULL REFERENCES Company,
buyer VARCHAR2(20) NOT NULL REFERENCES Company,
price NUMBER NOT NULL
);

CREATE TABLE Ownership (
company VARCHAR2(20) NOT NULL REFERENCES Company,
shareholder VARCHAR2(20) NOT NULL REFERENCES Company,
fraction NUMBER NOT NULL,
PRIMARY KEY (company, shareholder)
);

INSERT INTO Company VALUES ('Alfa');
INSERT INTO Company VALUES ('Beta');
INSERT INTO Company VALUES ('Gamma');
INSERT INTO Company VALUES ('Delta');
INSERT INTO Company VALUES ('Omega');
INSERT INTO Sales VALUES (1, 'Alfa', 'Beta', 100);
INSERT INTO Sales VALUES (2, 'Beta', 'Gamma', 40);
INSERT INTO Sales VALUES (3, 'Gamma', 'Alfa', 30);
INSERT INTO Sales VALUES (4, 'Delta', 'Alfa', 20);
INSERT INTO Sales VALUES (5, 'Alfa', 'Delta', 10);
INSERT INTO Sales VALUES (6, 'Beta', 'Alfa', 5);
INSERT INTO Sales VALUES (7, 'Omega', 'Beta', 50);
INSERT INTO Sales VALUES (8, 'Gamma', 'Beta', 25);
INSERT INTO Sales VALUES (9, 'Delta', 'Beta', 10);
INSERT INTO Sales VALUES (10, 'Alfa', 'Gamma', 60);
INSERT INTO Sales VALUES (11, 'Gamma', 'Delta', 15);
INSERT INTO Ownership VALUES ('Beta', 'Alfa', 0.5);
INSERT INTO Ownership VALUES ('Gamma', 'Alfa', 0.3);
INSERT INTO Ownership VALUES ('Gamma', 'Beta', 0.2);
INSERT INTO Ownership VALUES ('Delta', 'Gamma', 1);
