CREATE TABLE geraet (
    geraet_id       INTEGER NOT NULL PRIMARY KEY,
    modell_name     TEXT    NOT NULL
        REFERENCES geraetemodell (name) ON UPDATE CASCADE ON DELETE RESTRICT,
    ist_leihgeraet  INTEGER NOT NULL DEFAULT 0 CHECK (ist_leihgeraet IN (0, 1)),
    kaufbeleg_id    INTEGER
        REFERENCES kaufbeleg (kaufbeleg_id) ON DELETE RESTRICT
);

CREATE INDEX idx_geraet_modell_name                ON geraet (modell_name);
CREATE INDEX idx_geraet_kaufbeleg_id               ON geraet (kaufbeleg_id);
