CREATE TABLE geraet_bestellung (
    geraet_bestellung_id  INTEGER NOT NULL PRIMARY KEY,
    kunde_id              INTEGER NOT NULL
        REFERENCES kunde (kunde_id) ON DELETE RESTRICT,
    geraet_id             INTEGER NOT NULL
        REFERENCES geraet (geraet_id) ON DELETE RESTRICT,
    gutschein_id          INTEGER
        REFERENCES gutschein (gutschein_id) ON DELETE RESTRICT
);

CREATE INDEX idx_geraet_bestellung_kunde_id        ON geraet_bestellung (kunde_id);
CREATE INDEX idx_geraet_bestellung_geraet_id       ON geraet_bestellung (geraet_id);
CREATE INDEX idx_geraet_bestellung_gutschein_id    ON geraet_bestellung (gutschein_id);
