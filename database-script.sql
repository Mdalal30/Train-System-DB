-- 1. CREATE TABLE statements

--DROP TABLE CHECK_EVENT CASCADE CONSTRAINTS;
--DROP TABLE LINE_STATION CASCADE CONSTRAINTS;
--DROP TABLE HOLIDAY CASCADE CONSTRAINTS;
--DROP TABLE CARD CASCADE CONSTRAINTS;
--DROP TABLE STATION CASCADE CONSTRAINTS;
--DROP TABLE LINE CASCADE CONSTRAINTS;


SET DEFINE OFF;


CREATE TABLE LINE (
   line_id CHAR(2) PRIMARY KEY,
   line_name VARCHAR2(50) NOT NULL UNIQUE,
   line_mode VARCHAR2(50) NOT NULL
);


CREATE TABLE STATION (
   station_id    CHAR(5) PRIMARY KEY,
   station_name  VARCHAR2(100) NOT NULL UNIQUE,
   has_barriers  VARCHAR2(3)  NOT NULL CHECK (has_barriers IN ('YES','NO')),
   station_zone  NUMBER(1)    NOT NULL CHECK (station_zone BETWEEN 1 AND 6)
);


CREATE TABLE CARD (
   card_id CHAR(10) PRIMARY KEY,
   card_type VARCHAR2(20) NOT NULL
);


CREATE TABLE HOLIDAY (
   holiday_date DATE PRIMARY KEY,
   holiday_name VARCHAR2(50)
);


CREATE TABLE LINE_STATION (
   line_id CHAR(2) NOT NULL,
   station_id CHAR(5) NOT NULL,
   seq_no NUMBER,
   PRIMARY KEY (line_id, station_id),
   FOREIGN KEY (line_id) REFERENCES LINE(line_id),
   FOREIGN KEY (station_id) REFERENCES STATION(station_id)
);


CREATE TABLE CHECK_EVENT (
   event_id CHAR(15) PRIMARY KEY,
   event_type VARCHAR2(10) NOT NULL CHECK (event_type IN ('Entrance','Transit','Exit')),
   event_timestamp TIMESTAMP NOT NULL,
   fare NUMBER(10,2) CHECK (fare IS NULL OR fare >= 0),
   credit_before NUMBER(10,2) CHECK (credit_before IS NULL OR credit_before >= 0),
   credit_after NUMBER(10,2) CHECK (credit_after IS NULL OR credit_after >= 0),
   station_id CHAR(5) NOT NULL,
   line_id CHAR(2) NOT NULL,
   card_id CHAR(10) NOT NULL,
   FOREIGN KEY (station_id) REFERENCES STATION(station_id),
   FOREIGN KEY (line_id) REFERENCES LINE(line_id),
   FOREIGN KEY (card_id) REFERENCES CARD(card_id)
);


COMMIT;

-- 2. INSERT DATA 

INSERT INTO line (line_id, line_name, line_mode) VALUES ('L1', 'Central',   'Underground');
INSERT INTO line (line_id, line_name, line_mode) VALUES ('L2', 'District',  'Underground');
INSERT INTO line (line_id, line_name, line_mode) VALUES ('L3', 'Elizabeth', 'National Rail');

INSERT INTO station VALUES ('S101','Oxford Circus',          'YES', 1);
INSERT INTO station VALUES ('S102','Liverpool Street',       'YES', 1);
INSERT INTO station VALUES ('S103','Bank',                   'YES', 1);
INSERT INTO station VALUES ('S104','Stratford',              'YES', 3);
INSERT INTO station VALUES ('S105','Canary Wharf',           'YES', 2);
INSERT INTO station VALUES ('S106','Whitechapel',            'NO' , 2);
INSERT INTO station VALUES ('S107','Ealing Broadway',        'YES', 3);
INSERT INTO station VALUES ('S108','Wembley Park',           'YES', 4);
INSERT INTO station VALUES ('S109','Romford',                'NO' , 5);
INSERT INTO station VALUES ('S110','Shenfield',              'NO' , 6);
INSERT INTO station VALUES ('S111','Highbury and Islington', 'NO' , 2);
INSERT INTO station VALUES ('S112','Clapham Junction',       'NO' , 2);

-- Central Line
INSERT INTO line_station VALUES ('L1','S101',1);
INSERT INTO line_station VALUES ('L1','S102',2);
INSERT INTO line_station VALUES ('L1','S104',3);
INSERT INTO line_station VALUES ('L1','S107',4);
INSERT INTO line_station VALUES ('L1','S108',5);

-- District
INSERT INTO line_station VALUES ('L2','S103',1);
INSERT INTO line_station VALUES ('L2','S106',2);
INSERT INTO line_station VALUES ('L2','S107',3);
INSERT INTO line_station VALUES ('L2','S111',4);
INSERT INTO line_station VALUES ('L2','S112',5);

-- Elizabeth (NR)
INSERT INTO line_station VALUES ('L3','S102',1);
INSERT INTO line_station VALUES ('L3','S104',2);
INSERT INTO line_station VALUES ('L3','S105',3);
INSERT INTO line_station VALUES ('L3','S109',4);
INSERT INTO line_station VALUES ('L3','S110',5);

INSERT INTO card VALUES ('CARD000001','oyster');
INSERT INTO card VALUES ('CARD000002','bank');
INSERT INTO card VALUES ('CARD000003','paper_ticket');
INSERT INTO card VALUES ('CARD000004','oyster');
INSERT INTO card VALUES ('CARD000005','bank');
INSERT INTO card VALUES ('CARD000006','oyster');
INSERT INTO card VALUES ('CARD000007','bank');
INSERT INTO card VALUES ('CARD000008','bank');  -- auto-data commuter

-- 5. HOLIDAY

INSERT INTO holiday VALUES (DATE '2025-01-01','New Year''s Day');
INSERT INTO holiday VALUES (DATE '2025-05-05','Early May Bank Holiday');
INSERT INTO holiday VALUES (DATE '2025-08-25','Summer Bank Holiday');
INSERT INTO holiday VALUES (DATE '2025-12-25','Christmas Day');


-- 6. CHECK_EVENT – HAND-CRAFTED 
-- CARD000001 (oyster) – commuter

INSERT INTO check_event VALUES ('EVT000000000001','Entrance',TIMESTAMP '2025-06-01 07:45:00',0,20,20,'S104','L1','CARD000001');
INSERT INTO check_event VALUES ('EVT000000000002','Exit',    TIMESTAMP '2025-06-01 08:10:00',3.10,20,16.90,'S101','L1','CARD000001');


INSERT INTO check_event VALUES ('EVT000000000003','Entrance',TIMESTAMP '2025-06-01 18:00:00',0,16.90,16.90,'S101','L3','CARD000001');
INSERT INTO check_event VALUES ('EVT000000000004','Exit',    TIMESTAMP '2025-06-01 18:40:00',5.00,16.90,11.90,'S109','L3','CARD000001');


INSERT INTO check_event VALUES ('EVT000000000005','Entrance',TIMESTAMP '2025-06-02 07:30:00',0,11.90,11.90,'S102','L1','CARD000001');
INSERT INTO check_event VALUES ('EVT000000000006','Exit',    TIMESTAMP '2025-06-02 07:50:00',2.50,11.90,9.40,'S103','L1','CARD000001');

-- CARD000002 (bank) – holiday vs normal

INSERT INTO check_event VALUES ('EVT000000000007','Entrance',TIMESTAMP '2025-01-01 10:05:00',0,NULL,NULL,'S110','L3','CARD000002');
INSERT INTO check_event VALUES ('EVT000000000008','Exit',    TIMESTAMP '2025-01-01 10:50:00',5.50,NULL,NULL,'S102','L3','CARD000002');


INSERT INTO check_event VALUES ('EVT000000000009','Entrance',TIMESTAMP '2025-06-01 09:00:00',0,NULL,NULL,'S101','L1','CARD000002');
INSERT INTO check_event VALUES ('EVT000000000010','Exit',    TIMESTAMP '2025-06-01 09:20:00',2.50,NULL,NULL,'S103','L1','CARD000002');


INSERT INTO check_event VALUES ('EVT000000000011','Entrance',TIMESTAMP '2025-12-25 14:00:00',0,NULL,NULL,'S105','L3','CARD000002');
INSERT INTO check_event VALUES ('EVT000000000012','Exit',    TIMESTAMP '2025-12-25 14:40:00',4.80,NULL,NULL,'S109','L3','CARD000002');

-- CARD000003 (paper_ticket)

INSERT INTO check_event VALUES ('EVT000000000013','Entrance',TIMESTAMP '2025-05-05 11:00:00',0,NULL,NULL,'S108','L1','CARD000003');
INSERT INTO check_event VALUES ('EVT000000000014','Exit',    TIMESTAMP '2025-05-05 11:35:00',3.20,NULL,NULL,'S104','L1','CARD000003');


INSERT INTO check_event VALUES ('EVT000000000015','Entrance',TIMESTAMP '2025-06-03 13:10:00',0,NULL,NULL,'S103','L2','CARD000003');
INSERT INTO check_event VALUES ('EVT000000000016','Exit',    TIMESTAMP '2025-06-03 13:25:00',2.40,NULL,NULL,'S106','L2','CARD000003');

-- CARD000004 (oyster) – heavy user 1 day

INSERT INTO check_event VALUES ('EVT000000000017','Entrance',TIMESTAMP '2025-06-01 07:00:00',0,30,30,'S101','L1','CARD000004');
INSERT INTO check_event VALUES ('EVT000000000018','Exit',    TIMESTAMP '2025-06-01 07:12:00',2.50,30,27.50,'S102','L1','CARD000004');


INSERT INTO check_event VALUES ('EVT000000000019','Entrance',TIMESTAMP '2025-06-01 07:20:00',0,27.50,27.50,'S102','L3','CARD000004');
INSERT INTO check_event VALUES ('EVT000000000020','Exit',    TIMESTAMP '2025-06-01 07:35:00',2.80,27.50,24.70,'S105','L3','CARD000004');


INSERT INTO check_event VALUES ('EVT000000000021','Entrance',TIMESTAMP '2025-06-01 12:00:00',0,24.70,24.70,'S103','L2','CARD000004');
INSERT INTO check_event VALUES ('EVT000000000022','Exit',    TIMESTAMP '2025-06-01 12:10:00',2.40,24.70,22.30,'S106','L2','CARD000004');


INSERT INTO check_event VALUES ('EVT000000000023','Entrance',TIMESTAMP '2025-06-01 12:20:00',0,22.30,22.30,'S106','L2','CARD000004');
INSERT INTO check_event VALUES ('EVT000000000024','Exit',    TIMESTAMP '2025-06-01 12:30:00',2.40,22.30,19.90,'S103','L2','CARD000004');


-- CARD000005 (bank) – NR only

INSERT INTO check_event VALUES ('EVT000000000025','Entrance',TIMESTAMP '2025-06-02 08:05:00',0,NULL,NULL,'S109','L3','CARD000005');
INSERT INTO check_event VALUES ('EVT000000000026','Exit',    TIMESTAMP '2025-06-02 08:40:00',5.00,NULL,NULL,'S102','L3','CARD000005');


INSERT INTO check_event VALUES ('EVT000000000027','Entrance',TIMESTAMP '2025-06-03 07:55:00',0,NULL,NULL,'S110','L3','CARD000005');
INSERT INTO check_event VALUES ('EVT000000000028','Exit',    TIMESTAMP '2025-06-03 08:35:00',5.50,NULL,NULL,'S102','L3','CARD000005');


-- CARD000006 (oyster) – UG + NR

INSERT INTO check_event VALUES ('EVT000000000029','Entrance',TIMESTAMP '2025-06-01 08:10:00',0,15,15,'S107','L1','CARD000006');
INSERT INTO check_event VALUES ('EVT000000000030','Exit',    TIMESTAMP '2025-06-01 08:40:00',3.10,15,11.90,'S101','L1','CARD000006');


INSERT INTO check_event VALUES ('EVT000000000031','Entrance',TIMESTAMP '2025-06-01 18:05:00',0,11.90,11.90,'S101','L1','CARD000006');
INSERT INTO check_event VALUES ('EVT000000000032','Exit',    TIMESTAMP '2025-06-01 18:25:00',2.50,11.90,9.40,'S103','L2','CARD000006');


INSERT INTO check_event VALUES ('EVT000000000033','Entrance',TIMESTAMP '2025-06-03 09:15:00',0,9.40,9.40,'S104','L3','CARD000006');
INSERT INTO check_event VALUES ('EVT000000000034','Exit',    TIMESTAMP '2025-06-03 09:35:00',2.80,9.40,6.60,'S105','L3','CARD000006');


-- CARD000007 (bank) – multi-mode + incomplete

INSERT INTO check_event VALUES ('EVT000000000035','Entrance',TIMESTAMP '2025-06-02 10:00:00',0,NULL,NULL,'S111','L2','CARD000007');
INSERT INTO check_event VALUES ('EVT000000000036','Exit',    TIMESTAMP '2025-06-02 10:20:00',2.80,NULL,NULL,'S104','L2','CARD000007');


INSERT INTO check_event VALUES ('EVT000000000037','Transit', TIMESTAMP '2025-06-02 10:25:00',0,NULL,NULL,'S104','L1','CARD000007');
INSERT INTO check_event VALUES ('EVT000000000038','Exit',    TIMESTAMP '2025-06-02 10:40:00',2.50,NULL,NULL,'S101','L1','CARD000007');


INSERT INTO check_event VALUES ('EVT000000000039','Entrance',TIMESTAMP '2025-06-03 18:00:00',7.00,NULL,NULL,'S103','L2','CARD000007');


-- Exit without matching entrance
INSERT INTO check_event VALUES ('EVT000000000040','Exit',TIMESTAMP '2025-06-02 12:05:00',2.80,NULL,NULL,'S102','L1','CARD000002');


-- 7. AUTO-GENERATED DATA (CONNECT BY)
-- CARD000008 – simple commuter for 5 days

-- 5-day morning Entrances
INSERT INTO check_event
SELECT
   'E_COMMUTE_IN_'||LEVEL,
   'Entrance',
   TIMESTAMP '2025-06-10 08:00:00' + NUMTODSINTERVAL(24*(LEVEL-1),'HOUR'),
   0,NULL,NULL,
   'S104','L1','CARD000008'
FROM dual CONNECT BY LEVEL <= 5;


-- 5-day morning Exits
INSERT INTO check_event
SELECT
   'E_COMMUTE_OUT_'||LEVEL,
   'Exit',
   TIMESTAMP '2025-06-10 08:30:00' + NUMTODSINTERVAL(24*(LEVEL-1),'HOUR'),
   3,NULL,NULL,
   'S103','L1','CARD000008'
FROM dual CONNECT BY LEVEL <= 5;


COMMIT;

----3. CREATE VIEW statements
----view1---
CREATE OR REPLACE VIEW vw_check_events_detailed AS
SELECT
    ce.event_id,
    ce.event_type,
    ce.event_timestamp,
    ce.fare,
    ce.credit_before,
    ce.credit_after,
    ce.card_id,
    c.card_type,
    ce.station_id,
    s.station_name,
    s.station_zone,
    s.has_barriers,
    ce.line_id,
    l.line_name,
    l.line_mode
FROM check_event ce
JOIN card    c ON ce.card_id    = c.card_id
JOIN station s ON ce.station_id = s.station_id
JOIN line    l ON ce.line_id    = l.line_id;

SELECT *
FROM vw_check_events_detailed
ORDER BY event_timestamp, event_id;


----view2---
CREATE OR REPLACE VIEW vw_card_daily_activity AS
SELECT
    TRUNC(ce.event_timestamp) AS travel_date,
    ce.card_id,
    c.card_type,
    MIN(ce.event_timestamp) AS first_tap_time,
    MAX(ce.event_timestamp) AS last_tap_time,
    COUNT(*)                AS total_events,
    SUM(ce.fare)            AS total_fare,
    SUM(CASE WHEN ce.event_type = 'Entrance' THEN 1 ELSE 0 END) AS entrances,
    SUM(CASE WHEN ce.event_type = 'Exit'     THEN 1 ELSE 0 END) AS exits,
    SUM(CASE WHEN ce.event_type = 'Transit'  THEN 1 ELSE 0 END) AS transits
FROM check_event ce
JOIN card c
  ON ce.card_id = c.card_id
GROUP BY
    TRUNC(ce.event_timestamp),
    ce.card_id,
    c.card_type;
SELECT *
FROM vw_card_daily_activity
ORDER BY travel_date, card_id;

------view3-----
CREATE OR REPLACE VIEW vw_station_daily_usage AS
SELECT
    TRUNC(ce.event_timestamp) AS usage_date,
    ce.station_id,
    s.station_name,
    s.station_zone,
    COUNT(*) AS total_taps,
    SUM(CASE WHEN ce.event_type = 'Entrance' THEN 1 ELSE 0 END) AS entrances,
    SUM(CASE WHEN ce.event_type = 'Exit'     THEN 1 ELSE 0 END) AS exits,
    SUM(CASE WHEN ce.event_type = 'Transit'  THEN 1 ELSE 0 END) AS transits
FROM check_event ce
JOIN station s
  ON ce.station_id = s.station_id
GROUP BY
    TRUNC(ce.event_timestamp),
    ce.station_id,
    s.station_name,
    s.station_zone;
SELECT *
FROM vw_station_daily_usage
ORDER BY usage_date, station_id;

-------view4-----
CREATE OR REPLACE VIEW vw_card_mode_usage AS
SELECT
    ce.card_id,
    c.card_type,
    COUNT(DISTINCT l.line_mode) AS distinct_modes_used,
    MIN(l.line_mode)            AS min_mode_label,
    MAX(l.line_mode)            AS max_mode_label,
    SUM(ce.fare)                AS total_fare
FROM check_event ce
JOIN card c
  ON ce.card_id = c.card_id
JOIN line l
  ON ce.line_id = l.line_id
GROUP BY
    ce.card_id,
    c.card_type;
SELECT *
FROM vw_card_mode_usage
ORDER BY card_id;

-- 4. SQL QUERIES (12 queries)
-------Query1-------------
SELECT
    TRUNC(event_timestamp) AS travel_date,
    COUNT(*)               AS total_events
FROM check_event
GROUP BY TRUNC(event_timestamp)
ORDER BY travel_date;

---------Query2--------
SELECT
    s.station_name,
    s.station_zone,
    COUNT(*) AS total_taps
FROM check_event ce
JOIN station s
  ON ce.station_id = s.station_id
GROUP BY
    s.station_name,
    s.station_zone
ORDER BY total_taps DESC, s.station_name;

-------Query3---------
SELECT
    s.station_name,
    s.station_zone,
    SUM(CASE WHEN ce.event_type = 'Entrance' THEN 1 ELSE 0 END) AS entrances,
    SUM(CASE WHEN ce.event_type = 'Exit'     THEN 1 ELSE 0 END) AS exits,
    SUM(CASE WHEN ce.event_type = 'Transit'  THEN 1 ELSE 0 END) AS transits,
    COUNT(*) AS total_taps
FROM check_event ce
JOIN station s
  ON ce.station_id = s.station_id
GROUP BY
    s.station_name,
    s.station_zone
ORDER BY total_taps DESC, s.station_name;

--------Query4-----------
SELECT
    l.line_name,
    l.line_mode,
    COUNT(*) AS total_taps
FROM check_event ce
JOIN line l
  ON ce.line_id = l.line_id
GROUP BY
    l.line_name,
    l.line_mode
ORDER BY total_taps DESC, l.line_name;

--------Query5-----------
SELECT
    TO_CHAR(event_timestamp, 'HH24') AS hour_of_day,
    COUNT(*)                         AS total_taps
FROM check_event
GROUP BY TO_CHAR(event_timestamp, 'HH24')
ORDER BY total_taps DESC, hour_of_day;

--------Query6-----------
SELECT
    travel_date,
    card_id,
    card_type,
    total_events,
    total_fare
FROM vw_card_daily_activity
ORDER BY travel_date, card_id;

--------Query7----------
SELECT
    travel_date,
    card_id,
    card_type,
    first_tap_time,
    last_tap_time,
    total_events
FROM vw_card_daily_activity
ORDER BY travel_date, card_id;

--------Query8----------
SELECT
    CASE
        WHEN h.holiday_date IS NOT NULL THEN 'Holiday'
        ELSE 'Non-holiday'
    END AS day_type,
    SUM(ce.fare) AS total_fare
FROM check_event ce
LEFT JOIN holiday h
  ON TRUNC(ce.event_timestamp) = h.holiday_date
GROUP BY
    CASE
        WHEN h.holiday_date IS NOT NULL THEN 'Holiday'
        ELSE 'Non-holiday'
    END
ORDER BY day_type;

--------Query9----------
SELECT
    CASE
        WHEN h.holiday_date IS NOT NULL THEN 'Holiday'
        ELSE 'Non-holiday'
    END AS day_type,
    s.station_name,
    COUNT(*) AS total_taps
FROM check_event ce
JOIN station s
  ON ce.station_id = s.station_id
LEFT JOIN holiday h
  ON TRUNC(ce.event_timestamp) = h.holiday_date
GROUP BY
    CASE
        WHEN h.holiday_date IS NOT NULL THEN 'Holiday'
        ELSE 'Non-holiday'
    END,
    s.station_name
ORDER BY
    day_type,
    total_taps DESC,
    s.station_name;

--------Query10----------
SELECT
    card_id,
    card_type,
    distinct_modes_used,
    total_fare
FROM vw_card_mode_usage
WHERE distinct_modes_used > 1
ORDER BY card_id;

--------Query11----------
SELECT
    card_id,
    card_type,
    distinct_modes_used,
    total_fare
FROM vw_card_mode_usage
WHERE distinct_modes_used = 1
  AND min_mode_label = 'National Rail'
  AND max_mode_label = 'National Rail'
ORDER BY card_id;

--------Query12----------
SELECT
    travel_date,
    card_id,
    card_type,
    total_events,
    total_fare,
    first_tap_time,
    last_tap_time
FROM vw_card_daily_activity
WHERE total_events > 6
ORDER BY total_events DESC, travel_date, card_id;

