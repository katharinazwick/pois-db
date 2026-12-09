CREATE TABLE wareneingang_gebucht (
    order_id    TEXT NOT NULL PRIMARY KEY CHECK (length(trim(order_id)) > 0),
    gebucht_am  TEXT NOT NULL
);
