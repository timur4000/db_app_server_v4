CREATE VIEW hr.v_ws_week_v1 AS
 SELECT b.id_row AS "IdRow",
    a.id_work_shift AS "IdWorkShift",
    a.f_code AS "CodeObject",
    a.f_rank AS "RankObject",
    b.f_hour AS "HourStart",
    b.f_minute AS "MinuteStart",
    b.is_enabled AS "IsEnabled",
    b.id_day AS "IdDay",
    b.id_day AS "NumberDay",
    ('week_day_'::text || b.id_day) AS "CodeDay",
    ((lpad((b.f_hour)::text, 2, '0'::text) || ':'::text) || lpad((b.f_minute)::text, 2, '0'::text)) AS "StartTime",
    "right"(fx.date_to_string_minutes((((('2024-01-01'::text)::date + ('01:00:00'::interval * (b.f_hour)::double precision)) + ('00:01:00'::interval * (b.f_minute)::double precision)) + ('00:01:00'::interval * (b.f_duration_minutes)::double precision))), 5) AS "EndTime",
    (EXTRACT(hour FROM (((('2024-01-01'::text)::date + ('01:00:00'::interval * (b.f_hour)::double precision)) + ('00:01:00'::interval * (b.f_minute)::double precision)) + ('00:01:00'::interval * (b.f_duration_minutes)::double precision))))::smallint AS "HourEnd",
    (EXTRACT(minute FROM (((('2024-01-01'::text)::date + ('01:00:00'::interval * (b.f_hour)::double precision)) + ('00:01:00'::interval * (b.f_minute)::double precision)) + ('00:01:00'::interval * (b.f_duration_minutes)::double precision))))::smallint AS "MinuteEnd",
        CASE
            WHEN ((((b.f_hour * 60) + b.f_minute) + b.f_duration_minutes) < (60 * 24)) THEN 0
            ELSE 1
        END AS "NextDay",
    b.f_duration_minutes AS "DurationMinutes"
   FROM (hr.ws_main a
     JOIN hr.ws_week b ON ((a.id_work_shift = b.id_work_shift)))
  ORDER BY a.f_rank, b.id_work_shift, b.id_day;