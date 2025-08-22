CREATE FUNCTION wms.rs_mvt_v1(v_id_lang integer, v_id_object bigint DEFAULT 0) RETURNS TABLE("IdMov" bigint, "IdPerson" integer, "IdLocation" integer, "CodeLocation" text, "LineLocation" text, "PathLocation" text, "IdDest" integer, "CodeDest" text, "LineDest" text, "PathDest" text, "DateMov" timestamp without time zone, "DateMovText" text, "ItemsTotal" integer, "ItemsMoved" integer, "ItemsDraft" integer, "CostTotal" numeric, "CostMoved" numeric, "CostDraft" numeric, "CodeMov" text, "Rank" text, "NameLocation" text, "NameDest" text, "NamePerson" text, "NameMov" text, "NoteMov" text)
    LANGUAGE plpgsql
    AS $$

DECLARE 

  x_empty TEXT := ''::TEXT;

  rb_location      INTEGER := ( SELECT id_entity FROM xm.a_entity WHERE f_code = cx.ce_location()  );
  vx_mov_code_name TEXT    := ( select f_name    FROM wms.mv_type WHERE f_code = 'transfer'        );

BEGIN

v_id_object  := COALESCE(v_id_object,  0);
v_id_lang    := COALESCE(v_id_lang,    0);

RETURN QUERY SELECT 

a1.*,

COALESCE( c1.f_name , a1."CodeLocation" )      AS "NameLocation",
COALESCE( c2.f_name , a1."CodeDest"     )      AS "NameDest",

xm.f_person_name(p1.person_sn, p1.person_fn, p1.person_pn)       as "NamePerson",

COALESCE( m1.f_name , vx_mov_code_name || ' - ' || a1."CodeMov") AS "NameMov",
COALESCE( m1.f_note , x_empty                                  ) AS "NoteMov"

FROM wms.v_mvt_v1  a1         

INNER JOIN (SELECT id_object, f_name FROM xc.t_classifier WHERE id_entity = rb_location      AND id_lang = v_id_lang )  c1 ON a1."IdLocation" = c1.id_object
INNER JOIN (SELECT id_object, f_name FROM xc.t_classifier WHERE id_entity = rb_location      AND id_lang = v_id_lang )  c2 ON a1."IdDest"     = c2.id_object

LEFT JOIN (SELECT * FROM xm.h_person_txt    where id_lang = v_id_lang) p1 ON a1."IdPerson"   = p1.id_person
LEFT JOIN (SELECT * FROM wms.mv_main_txt    where id_lang = v_id_lang) m1 ON a1."IdMov"      = m1.id_mov

WHERE 

( (a1."IdMov" = v_id_object) OR (v_id_object < 1) ) 

ORDER BY "Rank";


END; $$;