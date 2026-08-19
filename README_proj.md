# TFL Tap Event Database

A relational database design and implementation project modelling a public transport (TfL-style) passenger tap-event system, covering conceptual design, ER modelling, normalization, schema implementation, analytical views, and SQL querying.

## Project Overview

The system stores and analyses passenger tap events (entrance, transit, exit) across a transport network of stations and lines. It is designed purely for historical analysis, it does not calculate fares, control gates in real time, or reconstruct full passenger journeys. Each tap is stored independently, exactly as received from an external event feed and fare engine.

## Files


| File                  | Description                                                                                                                                                                                        |
| --------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `design-document.pdf` | Full design document: assumptions, ER diagram, relationship definitions, relational schema derivation, normalization (1NF → 3NF), the 4 analytical views, and the 12 SQL queries with explanations |
| `database-script.sql` | Complete SQL script: `CREATE TABLE` statements, seed data (`INSERT`s), `CREATE VIEW` statements, and the 12 analytical queries                                                                     |




## Key Design Assumptions

- The database is a historical record, not a real-time fare or gate-control system.
- Taps are never combined into journeys - each `CHECK_EVENT` stands alone.
- No personal information is stored on cards; only a `card_id` and `card_type`.
- Fare values are supplied externally (from a fare engine) and simply stored, not computed.
- Missing/partial/out-of-order events (e.g. entrance without exit) are expected and must be storable without rejection.



## Entity-Relationship Model

**Entities:** `STATION`, `LINE`, `CARD`, `HOLIDAY`, `CHECK_EVENT`

**Relationships:**

- `CHECK_EVENT` - `uses` - `CARD` (1:N)
- `CHECK_EVENT` - `occurs_at` - `STATION` (1:N)
- `CHECK_EVENT` - `on_Line` - `LINE` (1:N)
- `LINE` - `has_stop` - `STATION` (M:N, resolved via `LINE_STATION` junction table)
- `CHECK_EVENT` - `is_Holiday` - `HOLIDAY` (0..* : 0..1, a derived relationship matching event date to holiday date)



## Relational Schema

```
LINE (line_id PK, line_name, mode)
STATION (station_id PK, station_name, has_barriers)
CARD (card_id PK, card_type)
HOLIDAY (holiday_date PK, holiday_name)
LINE_STATION (line_id PK/FK, station_id PK/FK)
CHECK_EVENT (event_id PK, event_type, event_timestamp, fare, credit_before,
             credit_after, station_id FK, line_id FK, card_id FK)
```

The schema was verified against 1NF, 2NF, and 3NF - no transitive dependencies or partial dependencies were found, so no further decomposition was required.

## Database Objects (Oracle SQL)

**Tables:** `LINE`, `STATION`, `CARD`, `HOLIDAY`, `LINE_STATION`, `CHECK_EVENT`  with primary/foreign key constraints and `CHECK` constraints enforcing non-negative fares/credit and a restricted `event_type` domain.

**Seed data:** 3 lines (Central, District, Elizabeth), 12 stations across zones 1–6, 8 cards of varying types (oyster, bank, paper_ticket), 4 UK bank holidays, and ~40 hand-crafted `CHECK_EVENT` rows covering commuter patterns, multi-mode travel, incomplete taps, and holiday activity, plus a 5-day auto-generated commuter pattern using `CONNECT BY`.

**Views:**

1. `vw_check_events_detailed` - full tap-event log joined with card, station, and line context.
2. `vw_card_daily_activity` - one row per card per day: total taps, fare, first/last tap time.
3. `vw_station_daily_usage` - per-station, per-day entrance/exit/transit counts.
4. `vw_card_mode_usage` - per-card count of distinct line modes used, plus total fare.



## SQL Queries

A set of 12 analytical queries built on the schema and views, covering:

1. Total tap events per day
2. Busiest stations by tap count
3. Entrances vs. exits vs. transits per station
4. Most-used lines by taps
5. Busiest hour of day network-wide
6. Daily spend per card
7. First/last tap per card per day
8. Fare revenue: holidays vs. non-holidays
9. Top stations used on holidays vs. non-holidays
10. Cards that travelled across multiple line modes
11. Cards that used only National Rail
12. Cards with unusually high daily tap counts (>6 events/day)



## Known Limitations

- The `CARD` table stores only `card_id` and `card_type` - it does not currently model a cardholder name or a bank card expiry date. Depending on how the source system associates cards with holders, this may be worth adding as an optional/nullable attribute in a future iteration.
- Journeys involving a transfer between different lines (without a shared transit tap) are stored as fully independent `CHECK_EVENT` rows with no explicit link between them; any correlation (e.g. by card + time proximity) has to be done at query time rather than via the schema itself.



## Requirements

- Oracle SQL (uses `NUMTODSINTERVAL`, `CONNECT BY`, Oracle-style `DATE`/`TIMESTAMP` literals) - tested in an environment such as Oracle Live SQL or Oracle SQL Developer.



## Usage

1. Run the `CREATE TABLE` section in `database-script.sql` to build the schema.
2. Run the `INSERT` section to load seed data.
3. Run the `CREATE VIEW` section to build the 4 analytical views.
4. Run any of the 12 queries at the end of the script to explore the data.

See `design-document.pdf` for the full write-up, ER diagram, and explanation of design decisions.