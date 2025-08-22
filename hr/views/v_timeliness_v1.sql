CREATE VIEW hr.v_timeliness_v1 AS
 WITH q_1 AS (
         SELECT b."IdWorkShift",
            fn.day_of_week(a.d_event) AS "NumberDay",
            (((a.d_event + ('01:00:00'::interval * (m.f_hour)::double precision)) + ('00:01:00'::interval * (m.f_minute)::double precision)))::timestamp(0) without time zone AS "TimeStartDefault",
            a.id_person AS "IdPerson",
            a.d_event AS "DateEvent",
            (a.d_first_enter)::timestamp(0) without time zone AS "FirstEnter",
            a.location_at_work AS "AtWork"
           FROM ((hr.k_attendance a
             JOIN hr.v_ws_person_v1 b ON ((a.id_person = b."IdPerson")))
             JOIN hr.ws_main m ON ((b."IdWorkShift" = m.id_work_shift)))
        ), q_2 AS (
         SELECT a."IdWorkShift",
            a."NumberDay",
            a."TimeStartDefault",
            a."IdPerson",
            a."DateEvent",
            a."FirstEnter",
            a."AtWork",
                CASE
                    WHEN (COALESCE(b.is_enabled, 0) = 0) THEN a."TimeStartDefault"
                    ELSE (((a."DateEvent" + ('01:00:00'::interval * (b.f_hour)::double precision)) + ('00:01:00'::interval * (b.f_minute)::double precision)))::timestamp(0) without time zone
                END AS "TimeStart"
           FROM (q_1 a
             LEFT JOIN hr.ws_week b ON (((a."IdWorkShift" = b.id_work_shift) AND (a."NumberDay" = b.id_day))))
        ), q_3 AS (
         SELECT x_1."IdWorkShift",
            x_1."NumberDay",
            x_1."IdPerson",
            x_1."DateEvent",
            x_1."FirstEnter",
            x_1."AtWork",
            x_1."TimeStart",
                CASE
                    WHEN (x_1."TimeStart" > x_1."FirstEnter") THEN (0)::bigint
                    ELSE fn.date_diff('sec'::text, x_1."FirstEnter", x_1."TimeStart")
                END AS "LateSeconds"
           FROM q_2 x_1
        ), q_4 AS (
         SELECT DISTINCT f."IdWorkShift",
            f."NumberDay",
            f."IdPerson",
            f."DateEvent",
            f."FirstEnter",
            f."AtWork",
            f."TimeStart",
            f."LateSeconds",
                CASE
                    WHEN (a.id_row IS NULL) THEN 0
                    ELSE 1
                END AS "Permission"
           FROM (q_3 f
             LEFT JOIN xm.h_absence a ON (((f."IdPerson" = a.id_person) AND (f."LateSeconds" > 0) AND (a.d_start <= f."FirstEnter") AND (a.d_end > f."FirstEnter"))))
        )
 SELECT x."IdWorkShift",
    x."NumberDay",
    x."IdPerson",
    x."DateEvent",
    x."FirstEnter",
    x."AtWork",
    x."TimeStart",
    (x."LateSeconds" * (1 - x."Permission")) AS "LateSeconds",
    x."Permission"
   FROM q_4 x
  ORDER BY x."DateEvent", x."FirstEnter", x."IdPerson";