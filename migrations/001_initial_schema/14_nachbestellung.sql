CREATE TABLE nachbestellung (
    nachbestellung_id  INTEGER NOT NULL PRIMARY KEY,
    bestellung_id      INTEGER NOT NULL
        REFERENCES bestellung (bestellung_id) ON DELETE CASCADE,
    modell_name        TEXT    NOT NULL
        REFERENCES geraetemodell (name) ON UPDATE CASCADE ON DELETE RESTRICT,
    menge              INTEGER NOT NULL CHECK (menge > 0)
);

CREATE INDEX idx_nachbestellung_bestellung_id   ON nachbestellung (bestellung_id);
CREATE INDEX idx_nachbestellung_modell_name     ON nachbestellung (modell_name);
