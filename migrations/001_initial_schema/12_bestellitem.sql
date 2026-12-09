CREATE TABLE bestellitem (
    bestellung_id     INTEGER NOT NULL
        REFERENCES bestellung (bestellung_id) ON DELETE CASCADE,
    modell_name       TEXT    NOT NULL
        REFERENCES geraetemodell (name) ON UPDATE CASCADE ON DELETE RESTRICT,
    menge             INTEGER NOT NULL CHECK (menge > 0),
    einzelpreis_cent  INTEGER NOT NULL CHECK (einzelpreis_cent >= 0),
    PRIMARY KEY (bestellung_id, modell_name)
);

CREATE INDEX idx_bestellitem_modell_name        ON bestellitem (modell_name);

CREATE TRIGGER trg_bestellitem_insert AFTER INSERT ON bestellitem
BEGIN
    UPDATE bestellung SET anzahl_modelle = (SELECT COUNT(*) FROM bestellitem WHERE bestellung_id = NEW.bestellung_id)
    WHERE bestellung_id = NEW.bestellung_id;
END;

CREATE TRIGGER trg_bestellitem_update AFTER UPDATE OF bestellung_id ON bestellitem
BEGIN
    UPDATE bestellung SET anzahl_modelle = (SELECT COUNT(*) FROM bestellitem WHERE bestellung_id = OLD.bestellung_id)
    WHERE bestellung_id = OLD.bestellung_id;
    UPDATE bestellung SET anzahl_modelle = (SELECT COUNT(*) FROM bestellitem WHERE bestellung_id = NEW.bestellung_id)
    WHERE bestellung_id = NEW.bestellung_id;
END;

CREATE TRIGGER trg_bestellitem_delete AFTER DELETE ON bestellitem
BEGIN
    UPDATE bestellung SET anzahl_modelle = (SELECT COUNT(*) FROM bestellitem WHERE bestellung_id = OLD.bestellung_id)
    WHERE bestellung_id = OLD.bestellung_id;
END;
