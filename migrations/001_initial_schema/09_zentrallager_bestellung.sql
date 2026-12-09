CREATE TABLE zentrallager_bestellung (
    zentrallager_bestellung_id  INTEGER NOT NULL PRIMARY KEY,
    order_id                    TEXT    NOT NULL UNIQUE CHECK (length(trim(order_id)) > 0),
    anlege_zeitpunkt            TEXT    NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%SZ', 'now'))
        CHECK (datetime(anlege_zeitpunkt) IS NOT NULL),
    geliefert_zeitpunkt         TEXT
        CHECK (geliefert_zeitpunkt IS NULL OR datetime(geliefert_zeitpunkt) IS NOT NULL)
);
