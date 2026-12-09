CREATE TABLE geraetemodell (
    name                TEXT    NOT NULL PRIMARY KEY CHECK (length(trim(name)) > 0),
    preis_cent          INTEGER NOT NULL CHECK (preis_cent >= 0),
    beliebtheitsklasse  TEXT    NOT NULL CHECK (beliebtheitsklasse IN ('A', 'B', 'C'))
);
