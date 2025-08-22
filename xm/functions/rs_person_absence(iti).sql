CREATE FUNCTION xm.rs_person_absence(v_id_lang integer, v_code_lang text DEFAULT ''::text, v_id_person integer DEFAULT 0) RETURNS TABLE("IdRow" bigint, "IdPerson" integer, "IdAbsence" integer, "IdInvoker" integer, "DateStart" text, "DateEnd" text, "DateCreate" text, "IsActive" integer, "IsPast" integer, "IsFuture" integer, "NameInvoker" text, "NameAbsence" text, "NoteAbsence" text, "RankObject" text, "Relevance" text, "RowNumber" bigint)
    LANGUAGE plpgsql
    AS $$

DECLARE x_outdated TEXT; x_current TEXT; x_future TEXT;
  
BEGIN

  v_id_lang := xm.f_get_id_lang(v_id_lang, v_code_lang);
    
  x_outdated := '1. ' || xm.f_translate(v_id_lang, 'tx_group_name_outdated_records');
  x_current  := '2. ' || xm.f_translate(v_id_lang, 'tx_group_name_current_records');
  x_future   := '3. ' || xm.f_translate(v_id_lang, 'tx_group_name_future_records');

RETURN QUERY 
  
SELECT 
  
g."IdRow",
g."IdPerson",
g."IdAbsence",
g."IdInvoker",
g."DateStart",
g."DateEnd",
g."DateCreate",
g."IsActive",
g."IsPast",
g."IsFuture",

g."NameInvoker",
g."NameAbsence",
g."NoteAbsence",

 (((((1000000 + g."IsPast" + g."IsActive" * 10 + g."IsFuture" * 100)::text) || '-'::text) || g."DateStart") || '-'::text) || (('1000000000000000'::bigint + g."IdRow")::text) AS "RankObject",
  CASE
      WHEN g."IsPast" = 1   THEN x_outdated
      ELSE
      CASE
      WHEN g."IsActive" = 1 THEN x_current
      ELSE                       x_future
      END
  END AS "Relevance",

  row_number() OVER (ORDER BY ((((((1000000 + g."IsPast" + g."IsActive" * 10 + g."IsFuture" * 100)::text) || '-'::text) || g."DateStart") || '-'::text) || (('1000000000000000'::bigint + g."IdRow")::text))) AS "RowNumber"
  
FROM ( 
   
   SELECT 
     
    a.id_row     AS "IdRow",
    a.id_person  AS "IdPerson",
    a.id_absence AS "IdAbsence",
    a.id_invoker AS "IdInvoker",
    
    fx.date_to_string_minutes(a.d_start)           AS "DateStart",
    fx.date_to_string_minutes(a.d_end)             AS "DateEnd",
    fx.date_to_string_minutes(a.d_create)          AS "DateCreate",
    fn.date_interval(a.d_start, a.d_end)   AS "IsActive",
    
        CASE
            WHEN a.d_end < CURRENT_TIMESTAMP THEN 1
            ELSE 0
        END AS "IsPast",
        CASE
            WHEN a.d_start > CURRENT_TIMESTAMP THEN 1
            ELSE 0
        END  AS "IsFuture",
     
    xm.f_person_name(k2.person_sn, k2.person_fn, k2.person_pn) AS "NameInvoker",
    COALESCE(f.f_name,  ''::TEXT)  AS "NameAbsence",
    COALESCE(k1.f_note, ''::TEXT)  AS "NoteAbsence"
   
   FROM xm.h_absence a
   inner JOIN xm.h_person  b  ON a.id_person  = b.id_person
   inner JOIN xc.rs_absence_v1(v_id_lang) f  ON a.id_absence = f.id_object
  
   LEFT JOIN (select * from xm.h_absence_txt where id_lang = v_id_lang ) k1 on a.id_row     = k1.id_row
   LEFT JOIN (select * from xm.h_person_txt  where id_lang = v_id_lang ) k2 on a.id_invoker = k2.id_person
   where b.id_person = v_id_person OR v_id_person < 1
  ) g
  ORDER BY ((((((1000000 + g."IsPast" + g."IsActive" * 10 + g."IsFuture" * 100)::text) || '-'::text) || g."DateStart") || '-'::text) || (('1000000000000000'::bigint + g."IdRow")::text));

END; $$;