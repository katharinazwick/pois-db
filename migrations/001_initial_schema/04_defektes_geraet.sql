CREATE TABLE defektes_geraet (
    geraet_id           INTEGER NOT NULL PRIMARY KEY
        REFERENCES geraet (geraet_id) ON DELETE CASCADE,
    schaeden            TEXT NOT NULL,
    defektbeschreibung  TEXT NOT NULL
);
