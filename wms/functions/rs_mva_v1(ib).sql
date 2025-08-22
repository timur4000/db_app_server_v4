CREATE FUNCTION wms.rs_mva_v1(v_id_lang integer, v_id_object bigint DEFAULT 0) RETURNS TABLE("IdMov" bigint, "IdPerson" integer, "IdLocation" integer, "CodeLocation" text, "LineLocation" text, "PathLocation" text, "DateMov" timestamp without time zone, "DateMovText" text, "ItemsTotal" integer, "ItemsMoved" integer, "ItemsDraft" integer, "CostTotal" numeric, "CostMoved" numeric, "CostDraft" numeric, "IdContract" integer, "CodeContract" text, "IdBatch" integer, "CodeBatch" text, "CodeMov" text, "IdMan" integer, "CodeMan" text, "IdAgent" integer, "CodeAgent" text, "Rank" text, "NameContract" text, "NameBatch" text, "NameMan" text, "NameAgent" text, "NameLocation" text, "NamePerson" text, "NameMov" text, "NoteMov" text)
    LANGUAGE plpgsql
    AS $$

DECLARE 

  x_empty TEXT := ''::TEXT;

  rb_location      INTEGER := ( SELECT id_entity FROM xm.a_entity WHERE f_code = cx.ce_location()      );
  rb_contractor    INTEGER := ( SELECT id_entity FROM xm.a_entity WHERE f_code = cx.ce_contractor()    );
  rb_manufacturer  INTEGER := ( SELECT id_entity FROM xm.a_entity WHERE f_code = cx.ce_manufacturer()  );

  vx_mov_code_name TEXT    := ( select f_name    FROM wms.mv_type WHERE f_code = 'arrival' );

  ----rb_type_contract INTEGER := ( SELECT id_entity FROM xm.a_entity WHERE f_code = cx.ce_type_contract() );

BEGIN

v_id_object  := COALESCE(v_id_object,  0);
v_id_lang    := COALESCE(v_id_lang,    0);

RETURN QUERY SELECT 

a1.*,

COALESCE ( n1.f_name, a1."CodeContract" || ' - ' || a1."CodeAgent" || ' - ' ||  a1."IdContract"::TEXT )  as "NameContract",
COALESCE ( n2.f_name, a1."CodeBatch"    || ' - ' || a1."CodeAgent" || ' - ' ||  a1."IdBatch"::TEXT    )  as "NameBatch",

COALESCE( a2.f_name, x_empty )      AS "NameMan",
COALESCE( a3.f_name, x_empty )      AS "NameAgent",
COALESCE( a4.f_name, x_empty )      AS "NameLocation",

xm.f_person_name(p1.person_sn, p1.person_fn, p1.person_pn)       as "NamePerson",

COALESCE( m1.f_name , vx_mov_code_name || ' - ' || a1."CodeMov") AS "NameMov",
COALESCE( m1.f_note , x_empty                                  ) AS "NoteMov"

FROM wms.v_mva_v1  a1         

---- INNER JOIN (SELECT id_object, f_name FROM xc.t_classifier WHERE id_entity = rb_currency      AND id_lang = v_id_lang )   a2 ON a1."IdCurrency"         = a2.id_object

INNER JOIN (SELECT id_object, f_name FROM xc.t_classifier WHERE id_entity = rb_manufacturer  AND id_lang = v_id_lang )   a2 ON a1."IdMan"            = a2.id_object
INNER JOIN (SELECT id_object, f_name FROM xc.t_classifier WHERE id_entity = rb_contractor    AND id_lang = v_id_lang )   a3 ON a1."IdAgent"          = a3.id_object
INNER JOIN (SELECT id_object, f_name FROM xc.t_classifier WHERE id_entity = rb_location      AND id_lang = v_id_lang )   a4 ON a1."IdLocation"       = a4.id_object

LEFT JOIN  (SELECT * FROM wms.v_contract_txt  where id_lang = v_id_lang) n1 ON a1."IdContract" = n1.id_contract
LEFT JOIN  (SELECT * FROM wms.v_batch_txt     where id_lang = v_id_lang) n2 ON a1."IdBatch"    = n2.id_batch
LEFT JOIN  (SELECT * FROM xm.h_person_txt     where id_lang = v_id_lang) p1 ON a1."IdPerson"   = p1.id_person
LEFT JOIN  (SELECT * FROM wms.mv_main_txt     where id_lang = v_id_lang) m1 ON a1."IdMov"      = m1.id_mov

WHERE 

( (a1."IdMov" = v_id_object) OR (v_id_object < 1) ) 

ORDER BY "Rank";


END; $$;