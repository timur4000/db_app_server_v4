CREATE VIEW xm.v_absence_now_v1 AS
 SELECT a1.id_row,
    a1.id_absence,
    a1.id_person
   FROM (xm.h_absence a1
     JOIN ( SELECT h_absence.id_person,
            max(h_absence.id_row) AS id_row_max
           FROM xm.h_absence
          WHERE ((h_absence.d_start <= LOCALTIMESTAMP) AND (h_absence.d_end > LOCALTIMESTAMP))
          GROUP BY h_absence.id_person) a2 ON ((a1.id_row = a2.id_row_max)))
  ORDER BY a1.id_person;