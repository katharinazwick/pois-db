CREATE TABLE gutschein (
    gutschein_id  INTEGER NOT NULL PRIMARY KEY,
    gueltig_bis   TEXT    NOT NULL CHECK (date(gueltig_bis) = gueltig_bis),
    betrag_cent   INTEGER NOT NULL CHECK (betrag_cent > 0)
);
