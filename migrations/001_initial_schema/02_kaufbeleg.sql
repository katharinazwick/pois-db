CREATE TABLE kaufbeleg (
    kaufbeleg_id  INTEGER NOT NULL PRIMARY KEY,
    kaufdatum     TEXT    NOT NULL CHECK (date(kaufdatum) = kaufdatum),
    preis_cent    INTEGER NOT NULL CHECK (preis_cent >= 0)
);
