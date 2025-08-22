CREATE FUNCTION wms.rs_contract_v1(v_id_lang integer, v_id_object integer DEFAULT 0) RETURNS TABLE("IdContract" integer, "IdTypeContract" integer, "DateStart" timestamp without time zone, "DateEnd" timestamp without time zone, "CodeTypeContract" text, "CodeContract" text, "IdAgent" integer, "CodeAgent" text, "Price" numeric, "IdCurrency" integer, "CodeCurrency" text, "FlagBatch" integer, "Rank" text, "NameContract" text, "NoteContract" text, "NameAgent" text, "NameCurrency" text, "NameTypeContract" text)
    LANGUAGE plpgsql
    AS $$

DECLARE 

  x_empty TEXT := ''::TEXT;

  rb_currency      INTEGER := ( SELECT id_entity FROM xm.a_entity WHERE f_code = cx.ce_currency()      );
  rb_contractor    INTEGER := ( SELECT id_entity FROM xm.a_entity WHERE f_code = cx.ce_contractor()    );
  rb_type_contract INTEGER := ( SELECT id_entity FROM xm.a_entity WHERE f_code = cx.ce_type_contract() );

BEGIN

v_id_object  := COALESCE(v_id_object,  0);
v_id_lang    := COALESCE(v_id_lang,    0);

RETURN QUERY
SELECT 

a1.*,

COALESCE ( n1.f_name, a1."CodeContract"::TEXT || ' - ' || a1."CodeAgent" || ' - ' ||  a1."CodeTypeContract" || ' - ' || a1."IdContract" )  as "NameContract",
COALESCE ( n1.f_note, x_empty )                                                                                                            as "NoteContract",

a3.f_name      AS "NameAgent",
a2.f_name      AS "NameCurrency",
a4.f_name      AS "NameTypeContract"

FROM wms.v_contract_v1  a1

INNER JOIN (SELECT id_object, f_name FROM xc.t_classifier WHERE id_entity = rb_currency      AND id_lang = v_id_lang )   a2 ON a1."IdCurrency"         = a2.id_object
INNER JOIN (SELECT id_object, f_name FROM xc.t_classifier WHERE id_entity = rb_contractor    AND id_lang = v_id_lang )   a3 ON a1."IdAgent"            = a3.id_object
INNER JOIN (SELECT id_object, f_name FROM xc.t_classifier WHERE id_entity = rb_type_contract AND id_lang = v_id_lang )   a4 ON a1."IdTypeContract"     = a4.id_object


LEFT JOIN (SELECT * FROM wms.w_contract_txt where id_lang = v_id_lang) n1 ON a1."IdContract" = n1.id_contract

WHERE 

(a1."IdContract" > 0) 

AND 

( (a1."IdContract" = v_id_object) OR (v_id_object < 1) ) 

ORDER BY "Rank";


END; $$;