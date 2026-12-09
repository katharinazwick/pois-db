CREATE TABLE datei (
    bestellung_id  INTEGER NOT NULL
        REFERENCES bestellung (bestellung_id) ON DELETE CASCADE,
    name           TEXT    NOT NULL CHECK (length(trim(name)) > 0),
    typ            TEXT    NOT NULL CHECK (length(trim(typ)) > 0),
    PRIMARY KEY (bestellung_id, name)
);
