CREATE FUNCTION wms.rs_mvtx_v2(v_id_lang integer, v_id_mov bigint DEFAULT 0) RETURNS TABLE("IdRow" bigint, "IdMov" bigint, "IdMovLast" bigint, "IdItem" bigint, "FlagReady" integer, "DateCreate" timestamp without time zone, "DateItem" timestamp without time zone, "SepReal" integer, "SepInt" integer, "FlagSep" integer, "IdCategory" integer, "PathCategory" text, "IdNomen" integer, "CodeNomen" text, "ModNomen" text, "IdMeasure" integer, "UnitPrice" numeric, "QtyTransfer" numeric, "PriceTransfer" numeric, "Qty2" numeric, "Price2" numeric, "InvNum" text, "RfidTag" text, "Barcode" text, "CodeItem" text, "CodeCell" text, "CodeLocation" text, "Rank" text, "NameNomen" text, "NameItem" text, "NoteItem" text, "NameMeasure" text, "NameLocation" text, "NameCategory" text, "IdBatch" integer, "CodeBatch" text, "NameBatch" text, "DateBatch" text, "IdContract" integer, "CodeContract" text, "NameContract" text, "IdAgent" integer, "CodeAgent" text, "NameAgent" text, "IdMan" integer, "CodeMan" text, "NameMan" text)
    LANGUAGE plpgsql
    AS $$

DECLARE 

  x_empty TEXT := ''::TEXT;

  rb_location    INTEGER := ( SELECT id_entity FROM xm.a_entity WHERE f_code = cx.ce_location()   );
  rb_categiry    INTEGER := ( SELECT id_entity FROM xm.a_entity WHERE f_code = cx.ce_wms_cat()    );
  rb_measure     INTEGER := ( SELECT id_entity FROM xm.a_entity WHERE f_code = cx.ce_measure()    );

BEGIN

v_id_mov     := COALESCE(v_id_mov,     0);
v_id_lang    := COALESCE(v_id_lang,    0);

RETURN QUERY SELECT 

  f.id_row              AS "IdRow",
  f.id_mov              AS "IdMov",
  a.id_mov_last         AS "IdMovLast",
  a.id_item             AS "IdItem",

  f.flag_action         AS "FlagReady",

  a.d_create            AS "DateCreate", ---- Дата поступления предмета на склад  ----
  a.d_item              AS "DateItem",   ---- Данное состояние актуально с этой даты по текущий момент ----

  a.sep_real            AS "SepReal",
  a.sep_int             AS "SepInt",

  SIGN(a.sep_real + a.sep_int)::INTEGER AS "FlagSep",

  k.id_cat              AS "IdCategory",
  d.path_object         AS "PathCategory",

  a.id_nomen            AS "IdNomen",
  k.f_code              AS "CodeNomen",

  k.f_mod               AS "ModNomen",
  m.id_object           AS "IdMeasure",


  a.unit_price                                   AS "UnitPrice",

  f.qty_item                                     AS "QtyTransfer",    ---- Количество товара на момент перемещения ----
  (f.qty_item * a.unit_price)::DECIMAL(19,4)     AS "PriceTransfer",

  a.qty_current                                  AS "Qty2",           ---- Количество товара на момент выборки ----
  (a.qty_current * a.unit_price)::DECIMAL(19,4)  AS "Price2",

  a.f_inv_num         AS "InvNum",

  a.f_rfid            AS "RfidTag",
  a.f_bar             AS "Barcode",
  a.f_code            AS "CodeItem",

  a.f_cell            AS "CodeCell",
  w.f_code            AS "CodeLocation",


  a.id_mov::TEXT || '-' || d.path_object || '-' || a.id_nomen::TEXT || '-' || a.flag_action::TEXT || '-' || a.f_inv_num       AS "Rank",

  ------- Далее идут локализованные названия ------- 

  COALESCE ( n1.f_name, k.f_code   )  as "NameNomen",
  COALESCE ( n2.f_name, x_empty    )  as "NameItem",
  COALESCE ( n2.f_note, x_empty    )  as "NoteItem",

  m.f_name            AS "NameMeasure",
  w.f_name            AS "NameLocation",
  d.f_name            AS "NameCategory",


  p."IdBatch",    
  p."CodeBatch",    
  p."NameBatch",     
  p."DateBatch",
   
  p."IdContract", 
  p."CodeContract", 
  p."NameContract",  

  p."IdAgent",
  p."CodeAgent",                    
  p."NameAgent",    
  
  p."IdMan", 
  p."CodeMan",   
  p."NameMan"

FROM        wms.w_item                      a

INNER JOIN  wms.w_nomen                     k   ON a.id_nomen    = k.id_nomen
INNER JOIN  xc.rs_wms_cat_v1 (v_id_lang)    d   ON k.id_cat      = d.id_object
INNER JOIN  xc.rs_measure_v1 (v_id_lang)    m   ON k.id_measure  = m.id_object

INNER JOIN  wms.mvtx                        f   ON a.id_item     = f.id_item

INNER JOIN  wms.mvt                         g   ON g.id_mov      = f.id_mov
INNER JOIN  wms.mv_main                     b   ON a.id_mov      = b.id_mov
INNER JOIN  xc.rs_location_v1 (v_id_lang)   w   ON a.id_location = w.id_object

----INNER JOIN  wms.w_batch                    c1  ON e.id_batch     = c1.id_batch
----INNER JOIN  wms.w_contract                 c2  ON c1.id_contract = c2.id_contract

INNER JOIN wms.rs_item_batch_in (v_id_lang) p  ON a.id_item = p."IdItem"

LEFT JOIN ( SELECT * FROM wms.w_nomen_txt where id_lang = v_id_lang ) n1 ON a.id_nomen   = n1.id_nomen
LEFT JOIN ( SELECT * FROM wms.w_item_txt  where id_lang = v_id_lang ) n2 ON a.id_item    = n2.id_item

WHERE g.id_mov = v_id_mov OR v_id_mov < 1 

ORDER BY a.id_mov, d.path_object, a.id_nomen, a.flag_action, a.f_inv_num;

END; $$;