CREATE FUNCTION wms.rs_item_v1(v_id_lang integer, v_id_item bigint DEFAULT 0) RETURNS TABLE("IdMov" bigint, "IdMovLast" bigint, "IdItem" bigint, "FlagArrival" integer, "FlagReady" integer, "DateCreate" timestamp without time zone, "DateItem" timestamp without time zone, "SepReal" integer, "SepInt" integer, "FlagSep" integer, "IdLocation" integer, "IdCategory" integer, "LineCategory" text, "PathCategory" text, "IdNomen" integer, "CodeNomen" text, "ModNomen" text, "IdMeasure" integer, "UnitPrice" numeric, "Qty1" numeric, "Price1" numeric, "Qty2" numeric, "Price2" numeric, "InvNum" text, "RfidTag" text, "Barcode" text, "CodeItem" text, "CodeCell" text, "IdKit" bigint, "Rank" text, "NameNomen" text, "NameItem" text, "NoteItem" text, "NameLocation" text, "NameCategory" text, "NameMeasure" text)
    LANGUAGE plpgsql
    AS $$

DECLARE 

  x_empty TEXT := ''::TEXT;

  rb_location    INTEGER := ( SELECT id_entity FROM xm.a_entity WHERE f_code = cx.ce_location()   );
  rb_categiry    INTEGER := ( SELECT id_entity FROM xm.a_entity WHERE f_code = cx.ce_wms_cat()    );
  rb_measure     INTEGER := ( SELECT id_entity FROM xm.a_entity WHERE f_code = cx.ce_measure()    );

BEGIN

v_id_item  := COALESCE(v_id_item,  0);
v_id_lang  := COALESCE(v_id_lang,  0);

RETURN QUERY SELECT 

a1.*,

COALESCE ( n1.f_name, a1."CodeNomen" )  as "NameNomen",
COALESCE ( n2.f_name, x_empty        )  as "NameItem",
COALESCE ( n2.f_note, x_empty        )  as "NoteItem",

COALESCE ( a2.f_name, x_empty        )  AS "NameLocation",
COALESCE ( a3.f_name, x_empty        )  AS "NameCategory",
COALESCE ( a4.f_name, x_empty        )  AS "NameMeasure"



FROM wms.v_item_v1  a1

INNER JOIN ( SELECT id_object, f_name FROM xc.t_classifier WHERE id_entity = rb_location  AND id_lang = v_id_lang )   a2 ON a1."IdLocation"  = a2.id_object
INNER JOIN ( SELECT id_object, f_name FROM xc.t_classifier WHERE id_entity = rb_categiry  AND id_lang = v_id_lang )   a3 ON a1."IdCategory"  = a3.id_object
INNER JOIN ( SELECT id_object, f_name FROM xc.t_classifier WHERE id_entity = rb_measure   AND id_lang = v_id_lang )   a4 ON a1."IdMeasure"   = a4.id_object

LEFT JOIN  (SELECT * FROM wms.w_nomen_txt    where id_lang = v_id_lang) n1 ON a1."IdNomen" = n1.id_nomen
LEFT JOIN  (SELECT * FROM wms.w_item_txt     where id_lang = v_id_lang) n2 ON a1."IdItem"  = n2.id_item

WHERE 

( (a1."IdItem" = v_id_item) OR (v_id_item < 1) ) 

ORDER BY "Rank";


END; $$;