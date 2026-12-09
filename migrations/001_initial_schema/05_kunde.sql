CREATE TABLE kunde (
    kunde_id     INTEGER NOT NULL PRIMARY KEY,
    name         TEXT NOT NULL CHECK (length(trim(name)) > 0),
    geburtstag   TEXT CHECK (geburtstag IS NULL OR date(geburtstag) = geburtstag),
    email        TEXT NOT NULL UNIQUE COLLATE NOCASE CHECK (email LIKE '%_@_%._%'),
    treuestatus  TEXT
);
