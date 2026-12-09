# Datenbank (SQLite)

## Befehle

```bash
python db/migrate.py                      # DB anlegen/aktualisieren
python db/migrate.py --seed               # DB anlegen/aktualisieren (inkl. Daten), (auch noch nach der Migration möglich)
python db/migrate.py --status             # angewendete und offene Migrationen anzeigen
python db/migrate.py --reset --yes        # Datei löschen und neu aufbauen
python db/migrate.py --reset --yes --seed # Datei löschen, neu aufbauen (inkl. Daten)

```

## Dateien

| Datei / Ordner | Zweck |
|---|---|
| `migrate.py` | baut die Datenbank auf |
| `migrations/001_initial_schema/NN_tabelle.sql` | Ausgangsschema |
| `migrations/NNN_name.sql` | spätere Änderungen|
| `seed/NN_tabelle.sql` | Beispieldaten (wird alphabetisch geladen) |

## connection

```
Data Source: SQLite
File: data/techvomeck.db
Schemas: all
```