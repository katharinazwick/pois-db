CREATE TABLE zentrallager_bestellitem (
    zentrallager_bestellung_id  INTEGER NOT NULL
        REFERENCES zentrallager_bestellung (zentrallager_bestellung_id) ON DELETE CASCADE,
    modell_name                 TEXT    NOT NULL
        REFERENCES geraetemodell (name) ON UPDATE CASCADE ON DELETE RESTRICT,
    menge_bestellt              INTEGER NOT NULL CHECK (menge_bestellt > 0),
    menge_erhalten              INTEGER CHECK (menge_erhalten IS NULL OR menge_erhalten >= 0),
    PRIMARY KEY (zentrallager_bestellung_id, modell_name)
);

CREATE INDEX idx_zentrallager_bestellitem_modell_name ON zentrallager_bestellitem (modell_name);
