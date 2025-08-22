CREATE FUNCTION wms.rs_nomen_v1(v_id_lang integer, v_id_nomen integer DEFAULT 0) RETURNS TABLE("IdNomen" integer, "IdCategory" integer, "IdBook" integer, "IdAsset" integer, "IdMeasure" integer, "Barcode" text, "Article" text, "ModNomen" text, "CodeNomen" text, "CodeCell" text, "PathCategory" text, "LevelCategory" integer, "ParentCategory" text, "CodeBook" text, "CodeAsset" text, "CodeMeasure" text, "Sep" integer, "SepReal" integer, "SepInt" integer, "RankNomen" text, "NameNomen" text, "NoteNomen" text, "NameBook" text, "NameAsset" text, "NameMeasure" text, "NameCategory" text)
    LANGUAGE plpgsql
    AS $$

DECLARE 

  x_empty TEXT := ''::TEXT;

  rb_book          INTEGER := ( SELECT id_entity FROM xm.a_entity WHERE f_code = cx.ce_ledger()        );
  rb_asset         INTEGER := ( SELECT id_entity FROM xm.a_entity WHERE f_code = cx.ce_asset()         );
  rb_measure       INTEGER := ( SELECT id_entity FROM xm.a_entity WHERE f_code = cx.ce_measure()       );
  rb_category      INTEGER := ( SELECT id_entity FROM xm.a_entity WHERE f_code = cx.ce_wms_cat()       );

BEGIN

v_id_nomen  := COALESCE(v_id_nomen,  0);
v_id_lang   := COALESCE(v_id_lang,   0);

RETURN QUERY
SELECT 

a1.*,

COALESCE(n1.f_name, a1."IdNomen"::TEXT || ' - ' || a1."CodeNomen" || ' - ' || a1."Article" )  as "NameNomen",
COALESCE(n1.f_note, x_empty)                                                                  as "NoteNomen",

a2.f_name      AS "NameBook",
a3.f_name      AS "NameAsset",
a4.f_name      AS "NameMeasure",
a5.f_name      AS "NameCategory"

FROM wms.v_nomen_v1  a1

 INNER JOIN (SELECT id_object, f_name FROM xc.t_classifier WHERE id_entity = rb_book      AND id_lang = v_id_lang )  a2 ON a1."IdBook"     = a2.id_object
 INNER JOIN (SELECT id_object, f_name FROM xc.t_classifier WHERE id_entity = rb_asset     AND id_lang = v_id_lang )  a3 ON a1."IdAsset"    = a3.id_object
 INNER JOIN (SELECT id_object, f_name FROM xc.t_classifier WHERE id_entity = rb_measure   AND id_lang = v_id_lang )  a4 ON a1."IdMeasure"  = a4.id_object
 INNER JOIN (SELECT id_object, f_name FROM xc.t_classifier WHERE id_entity = rb_category  AND id_lang = v_id_lang )  a5 ON a1."IdCategory" = a5.id_object

LEFT JOIN ( SELECT * FROM wms.w_nomen_txt where id_lang = v_id_lang ) n1 ON a1."IdNomen" = n1."id_nomen"

WHERE 

(a1."IdNomen" > 0) 
AND 
( (a1."IdNomen" = v_id_nomen) OR (v_id_nomen < 1) );


END; $$;