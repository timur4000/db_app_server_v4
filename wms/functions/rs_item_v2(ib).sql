CREATE FUNCTION wms.rs_item_v2(v_id_lang integer, v_id_item bigint DEFAULT 0) RETURNS TABLE("IdMov" bigint, "IdMovLast" bigint, "IdItem" bigint, "FlagArrival" integer, "FlagReady" integer, "DateCreate" timestamp without time zone, "DateItem" timestamp without time zone, "SepReal" integer, "SepInt" integer, "FlagSep" integer, "IdLocation" integer, "IdCategory" integer, "LineCategory" text, "PathCategory" text, "IdNomen" integer, "CodeNomen" text, "ModNomen" text, "IdMeasure" integer, "UnitPrice" numeric, "Qty1" numeric, "Price1" numeric, "Qty2" numeric, "Price2" numeric, "InvNum" text, "RfidTag" text, "Barcode" text, "CodeItem" text, "CodeCell" text, "IdKit" bigint, "Rank" text, "NameNomen" text, "NameItem" text, "NoteItem" text, "NameLocation" text, "NameCategory" text, "NameMeasure" text, "DateBatch" text, "IdBatch" integer, "CodeBatch" text, "NameBatch" text, "IdContract" integer, "CodeContract" text, "NameContract" text, "CodeAgent" text, "NameAgent" text, "CodeMan" text, "NameMan" text)
    LANGUAGE plpgsql
    AS $$

DECLARE 

  x_empty          TEXT    := ''::TEXT;
  rb_contractor    INTEGER := ( SELECT id_entity FROM xm.a_entity WHERE f_code = cx.ce_contractor()    );
  rb_manufacturer  INTEGER := ( SELECT id_entity FROM xm.a_entity WHERE f_code = cx.ce_manufacturer()  );

BEGIN

v_id_item := COALESCE(v_id_item, 0);
v_id_lang := COALESCE(v_id_lang, 0);

RETURN QUERY SELECT 

  a1.*,

  fx.two_dates_or_one(b3.d_start, b3.d_end) as "DateBatch",

  a2."IdBatch", 
  a2."CodeBatch", 
  COALESCE( n2.f_name, a2."CodeBatch")      as "NameBatch", 

  a2."IdContract", 
  a2."CodeContract", 
  COALESCE( n1.f_name, a2."CodeContract")   as "NameContract", 

  a2."CodeAgent",
  COALESCE(b2.f_name, x_empty) as "NameAgent",
  
  a2."CodeMan",
  COALESCE(b1.f_name, x_empty) as "NameMan"

  FROM wms.rs_item_v1              ( v_id_lang, v_id_item )  a1
  
  INNER JOIN wms.v_mva_v1          a2 ON a1."IdMov"   = a2."IdMov"
  
  INNER JOIN wms.w_batch           b3 ON a2."IdBatch" = b3.id_batch
  
  LEFT JOIN (SELECT * FROM wms.v_batch_txt    where id_lang = v_id_lang) n2 ON a2."IdBatch"    = n2.id_batch
  
  LEFT JOIN (SELECT * FROM wms.v_contract_txt where id_lang = v_id_lang) n1 ON a2."IdContract" = n1.id_contract
  
  LEFT JOIN (SELECT id_object, f_name FROM xc.t_classifier WHERE id_entity = rb_manufacturer  AND id_lang = v_id_lang )   b1 ON a2."IdMan"            = b1.id_object
  
  LEFT JOIN (SELECT id_object, f_name FROM xc.t_classifier WHERE id_entity = rb_contractor    AND id_lang = v_id_lang )   b2 ON a2."IdAgent"          = b2.id_object
  

ORDER BY a1."Rank";


END; $$;