CREATE FUNCTION wms.rs_item_batch_in(v_id_lang integer, v_id_item bigint DEFAULT 0) RETURNS TABLE("IdItem" bigint, "IdBatch" integer, "IdMan" integer, "IdAgent" integer, "CodeBatch" text, "DateBatch" text, "IdContract" integer, "CodeContract" text, "CodeAgent" text, "CodeMan" text, "NameMan" text, "NameAgent" text, "NameContract" text, "NameBatch" text)
    LANGUAGE plpgsql
    AS $$

DECLARE 

  x_empty TEXT := ''::TEXT;

  rb_contractor    INTEGER := ( SELECT id_entity FROM xm.a_entity WHERE f_code = cx.ce_contractor()    );
  rb_manufacturer  INTEGER := ( SELECT id_entity FROM xm.a_entity WHERE f_code = cx.ce_manufacturer()  );

BEGIN

v_id_item  := COALESCE(v_id_item,  0);
v_id_lang  := COALESCE(v_id_lang,  0);

RETURN QUERY SELECT 

a1.*,

COALESCE ( a2.f_name, x_empty )   AS "NameMan",
COALESCE ( a3.f_name, x_empty )   AS "NameAgent",

COALESCE ( n1.f_name, a1."CodeContract" || ' - ' || a1."CodeAgent" || ' - ' ||  a1."IdContract"::TEXT )  as "NameContract",
COALESCE ( n2.f_name, a1."CodeBatch"    || ' - ' || a1."CodeAgent" || ' - ' ||  a1."IdBatch"::TEXT    )  as "NameBatch"

---- xm.f_person_name(p1.person_sn, p1.person_fn, p1.person_pn) as "NamePerson"

FROM wms.v_item_batch_in  a1

  INNER JOIN (SELECT id_object, f_name FROM xc.t_classifier WHERE id_entity = rb_manufacturer AND id_lang = v_id_lang ) a2 ON a1."IdMan"    = a2.id_object
  INNER JOIN (SELECT id_object, f_name FROM xc.t_classifier WHERE id_entity = rb_contractor   AND id_lang = v_id_lang ) a3 ON a1."IdAgent"  = a3.id_object
  
  LEFT JOIN (SELECT * FROM wms.v_contract_txt where id_lang = v_id_lang) n1 ON a1."IdContract" = n1.id_contract
  LEFT JOIN (SELECT * FROM wms.v_batch_txt    where id_lang = v_id_lang) n2 ON a1."IdBatch"    = n2.id_batch
  
---- LEFT JOIN (SELECT * FROM xm.h_person_txt    where id_lang = v_id_lang) p1 ON a1."IdPerson"   = p1.id_person

WHERE 

( (a1."IdItem" = v_id_item) OR (v_id_item < 1) ) 

ORDER BY a1."IdItem";


END; $$;