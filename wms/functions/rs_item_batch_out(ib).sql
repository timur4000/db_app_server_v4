CREATE FUNCTION wms.rs_item_batch_out(v_id_lang integer, v_id_item bigint DEFAULT 0) RETURNS TABLE("IdItem" bigint, "IdBatch2" integer, "IdAgent2" integer, "CodeBatch2" text, "DateBatch2" text, "IdContract2" integer, "CodeContract2" text, "CodeAgent2" text, "NameAgent2" text, "NameContract2" text, "NameBatch2" text)
    LANGUAGE plpgsql
    AS $$

DECLARE 

  x_empty TEXT := ''::TEXT;

  rb_contractor    INTEGER := ( SELECT id_entity FROM xm.a_entity WHERE f_code = cx.ce_contractor()    );

BEGIN

v_id_item  := COALESCE(v_id_item, 0);
v_id_lang  := COALESCE(v_id_lang, 0);

RETURN QUERY SELECT 

a1.*,

COALESCE ( a3.f_name, x_empty )      AS "NameAgent2",
COALESCE ( n1.f_name, a1."CodeContract2" || ' - ' || a1."CodeAgent2" || ' - ' ||  a1."IdContract2"::TEXT )  as "NameContract2",
COALESCE ( n2.f_name, a1."CodeBatch2"    || ' - ' || a1."CodeAgent2" || ' - ' ||  a1."IdBatch2"::TEXT    )  as "NameBatch2"

---- xm.f_person_name(p1.person_sn, p1.person_fn, p1.person_pn) as "NamePerson"

FROM wms.v_item_batch_out  a1

INNER JOIN (SELECT id_object, f_name FROM xc.t_classifier WHERE id_entity = rb_contractor    AND id_lang = v_id_lang )   a3 ON a1."IdAgent2" = a3.id_object
LEFT JOIN  (SELECT * FROM wms.v_contract_txt where id_lang = v_id_lang) n1 ON a1."IdContract2" = n1.id_contract
LEFT JOIN  (SELECT * FROM wms.v_batch_txt    where id_lang = v_id_lang) n2 ON a1."IdBatch2"    = n2.id_batch

---- LEFT JOIN (SELECT * FROM xm.h_person_txt    where id_lang = v_id_lang) p1 ON a1."IdPerson"   = p1.id_person

WHERE 

( (a1."IdItem" = v_id_item) OR (v_id_item < 1) ) 

ORDER BY "IdItem";


END; $$;