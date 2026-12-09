CREATE VIEW lagerbestand AS
SELECT
    m.name                    AS modell_name,
    m.preis_cent / 100.0      AS preis_euro,
    m.beliebtheitsklasse      AS beliebtheitsklasse,
    COUNT(g.geraet_id)        AS bestand
FROM geraetemodell AS m
LEFT JOIN geraet AS g
       ON g.modell_name = m.name
      AND g.ist_leihgeraet = 0
      AND NOT EXISTS (SELECT 1 FROM defektes_geraet   AS d WHERE d.geraet_id = g.geraet_id)
      AND NOT EXISTS (SELECT 1 FROM geraet_bestellung AS b WHERE b.geraet_id = g.geraet_id)
GROUP BY m.name;
