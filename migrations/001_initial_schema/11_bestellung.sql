CREATE TABLE bestellung (
    bestellung_id     INTEGER NOT NULL PRIMARY KEY,
    kunde_id          INTEGER NOT NULL
        REFERENCES kunde (kunde_id) ON DELETE RESTRICT,
    anzahl_modelle    INTEGER NOT NULL DEFAULT 0 CHECK (anzahl_modelle >= 0),
    anlege_zeitpunkt  TEXT    NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%SZ', 'now'))
        CHECK (datetime(anlege_zeitpunkt) IS NOT NULL),
    status            TEXT    NOT NULL DEFAULT 'offen'
        CHECK (status IN ('offen', 'bestaetigt', 'abgelehnt', 'abgeschlossen'))
);

CREATE INDEX idx_bestellung_kunde_id            ON bestellung (kunde_id);
