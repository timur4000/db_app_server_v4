CREATE FUNCTION wms.rs_mvcx_v1(vi_lang integer, vi_mov bigint) RETURNS SETOF wms.v_mvcx_v1
    LANGUAGE plpgsql
    AS $$ 

DECLARE 

  x_empty TEXT := ''::TEXT;

BEGIN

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

  SIGN(a.sep_real + a.sep_int)::INTEGER as "FlagSep",

  k.id_cat              AS "IdCategory",

  COALESCE ( d.f_name, x_empty )       AS "NameCategory",

  d.path_object         AS "PathCategory",

  a.id_nomen            AS "IdNomen",
  k.f_code              AS "CodeNomen",
  
  COALESCE ( n1.f_name , x_empty )     AS "NameNomen",
  
  k.f_mod               AS "ModNomen",

  m.id_object           AS "IdMeasure",

  COALESCE ( m.f_name, x_empty )       AS "NameMeasure",


  a.unit_price                                  AS "UnitPrice",

  f.qty_before                                  AS "QtyBefore",
  (f.qty_before * a.unit_price)::DECIMAL(19,4)  AS "PriceBefore",

  f.qty_minus                                   AS "QtyMinus",
  (f.qty_minus * a.unit_price)::DECIMAL(19,4)   AS "PriceMinus",

  f.qty_after                                   AS "QtyAfter",
  (f.qty_after * a.unit_price)::DECIMAL(19,4)   AS "PriceAfter",

  a.f_inv_num         AS "InvNum",

  a.f_rfid            AS "RfidTag",
  a.f_bar             AS "Barcode",
  a.f_code            AS "CodeItem",

  COALESCE ( n2.f_name , x_empty )     AS "NameItem",
  COALESCE ( n2.f_note , x_empty )     AS "NoteItem",

  a.f_cell            AS "CodeCell",

  a.id_mov::TEXT || '-' || a.id_item::TEXT       AS "Rank"

FROM        wms.w_item   a

INNER JOIN  wms.w_nomen                 k   ON  a.id_nomen   = k.id_nomen
INNER JOIN  xc.rs_wms_cat_v1 (vi_lang)  d   ON  k.id_cat     = d.id_object
INNER JOIN  xc.rs_measure_v1 (vi_lang)  m   ON  k.id_measure = m.id_object

INNER JOIN  (SELECT * FROM wms.mvcx where id_mov = vi_mov OR vi_mov < 1 order by id_item)  f   ON a.id_item    = f.id_item

LEFT JOIN   (SELECT * FROM wms.w_nomen_txt where id_lang = vi_lang) n1 ON a.id_nomen   = n1.id_nomen
LEFT JOIN   (SELECT * FROM wms.w_item_txt  where id_lang = vi_lang) n2 ON a.id_item    = n2.id_item

ORDER BY a.id_mov, d.path_object, k.id_nomen, a.flag_action, a.id_item;

END $$;