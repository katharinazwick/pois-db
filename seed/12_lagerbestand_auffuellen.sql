-- Fills the stock up to the target quantities (uses the lagerbestand view, so it must run last).
CREATE TEMP TABLE soll (modell_name TEXT PRIMARY KEY, bestand INTEGER NOT NULL);
INSERT INTO soll VALUES
    ('USB-C-Kabel 2 m',      18),
    ('I-Phone 11',           10),
    ('Samsung Galaxy',       30),
    ('Huawei',                3),
    ('Funkmaus',             45),
    ('Mechanische Tastatur', 12),
    ('Monitor 27 Zoll',      20),
    ('Dockingstation',        9),
    ('Grafikkarte',           1);

CREATE TEMP TABLE fehlend AS
SELECT s.modell_name, s.bestand - COALESCE(l.bestand, 0) AS anzahl
FROM soll AS s LEFT JOIN lagerbestand AS l USING (modell_name);

WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n WHERE i < 1000)
INSERT INTO geraet (modell_name, ist_leihgeraet)
SELECT f.modell_name, 0 FROM fehlend AS f JOIN n ON n.i <= f.anzahl;

DROP TABLE fehlend;
DROP TABLE soll;
