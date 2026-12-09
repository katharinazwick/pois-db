CREATE VIEW bestellung_uebersicht AS
SELECT
    b.bestellung_id,
    b.kunde_id,
    b.anlege_zeitpunkt,
    b.status,
    b.anzahl_modelle,
    COALESCE(SUM(i.menge), 0)                      AS gesamtmenge,
    COALESCE(SUM(i.menge * i.einzelpreis_cent), 0) AS summe_cent
FROM bestellung AS b
LEFT JOIN bestellitem AS i USING (bestellung_id)
GROUP BY b.bestellung_id;
