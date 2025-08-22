CREATE VIEW hr.v_ws_main_v1 AS
 SELECT a.id_work_shift AS "IdWorkShift",
    a.f_code AS "CodeObject",
    a.f_rank AS "RankObject",
    a.f_hour AS "HourStart",
    a.f_minute AS "MinuteStart",
    ((lpad((a.f_hour)::text, 2, '0'::text) || ':'::text) || lpad((a.f_minute)::text, 2, '0'::text)) AS "StartTime",
    "right"(fx.date_to_string_minutes((((('2024-01-01'::text)::date + ('01:00:00'::interval * (a.f_hour)::double precision)) + ('00:01:00'::interval * (a.f_minute)::double precision)) + ('00:01:00'::interval * (a.f_duration_minutes)::double precision))), 5) AS "EndTime",
    (EXTRACT(hour FROM (((('2024-01-01'::text)::date + ('01:00:00'::interval * (a.f_hour)::double precision)) + ('00:01:00'::interval * (a.f_minute)::double precision)) + ('00:01:00'::interval * (a.f_duration_minutes)::double precision))))::smallint AS "HourEnd",
    (EXTRACT(minute FROM (((('2024-01-01'::text)::date + ('01:00:00'::interval * (a.f_hour)::double precision)) + ('00:01:00'::interval * (a.f_minute)::double precision)) + ('00:01:00'::interval * (a.f_duration_minutes)::double precision))))::smallint AS "MinuteEnd",
        CASE
            WHEN ((((a.f_hour * 60) + a.f_minute) + a.f_duration_minutes) < (60 * 24)) THEN 0
            ELSE 1
        END AS "NextDay",
    a.f_duration_minutes AS "DurationMinutes"
   FROM hr.ws_main a
  ORDER BY a.f_rank, a.f_hour, a.f_minute;