CREATE TABLE Player (
name VARCHAR2(20) PRIMARY KEY
);

CREATE TABLE Puzzle (
id NUMBER PRIMARY KEY,
content VARCHAR2(100) NOT NULL,
author VARCHAR2(20) NOT NULL REFERENCES Player
);

CREATE TABLE Challenge (
sender VARCHAR2(20) NOT NULL REFERENCES Player,
receiver VARCHAR2(20) NOT NULL REFERENCES Player,
puzzle NUMBER NOT NULL REFERENCES Puzzle,
received DATE NOT NULL,
solved DATE
);

INSERT INTO Player VALUES ('Alicja');
INSERT INTO Player VALUES ('Bob');
INSERT INTO Player VALUES ('Cyryl');
INSERT INTO Player VALUES ('Dorota');
INSERT INTO Puzzle VALUES (1, 'Ile to 2+2?', 'Alicja');
INSERT INTO Puzzle VALUES (2, 'Co ma 4 nogi?', 'Bob');
INSERT INTO Puzzle VALUES (3, 'Zagadka Sfinksa', 'Cyryl');
INSERT INTO Challenge VALUES ('Alicja', 'Bob', 1, DATE '2025-01-01', DATE '2025-01-02');
INSERT INTO Challenge VALUES ('Alicja', 'Cyryl', 1, DATE '2025-01-01', DATE '2025-01-01');
INSERT INTO Challenge VALUES ('Bob', 'Alicja', 2, DATE '2025-01-01', DATE '2025-01-01');
INSERT INTO Challenge VALUES ('Alicja', 'Dorota', 2, DATE '2025-01-02', DATE '2025-01-02');
INSERT INTO Challenge VALUES ('Bob', 'Cyryl', 2, DATE '2025-01-02', NULL);
INSERT INTO Challenge VALUES ('Bob', 'Dorota', 1, DATE '2025-01-03', DATE '2025-01-05');
INSERT INTO Challenge VALUES ('Cyryl', 'Bob', 3, DATE '2025-01-03', DATE '2025-01-03');
INSERT INTO Challenge VALUES ('Bob', 'Alicja', 3, DATE '2025-01-04', DATE '2025-01-06');
INSERT INTO Challenge VALUES ('Cyryl', 'Dorota', 1, DATE '2025-01-04', DATE '2025-01-05');
INSERT INTO Challenge VALUES ('Dorota', 'Cyryl', 2, DATE '2025-01-07', NULL);
