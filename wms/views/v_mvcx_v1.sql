CREATE VIEW wms.v_mvcx_v1 AS
 SELECT f.id_row AS "IdRow",
    g.id_mov AS "IdMov",
    a.id_mov_last AS "IdMovLast",
    a.id_item AS "IdItem",
    f.flag_action AS "FlagReady",
    a.d_create AS "DateCreate",
    a.d_item AS "DateItem",
    a.sep_real AS "SepReal",
    a.sep_int AS "SepInt",
    (sign(((a.sep_real + a.sep_int))::double precision))::integer AS "FlagSep",
    k.id_cat AS "IdCategory",
    ''::text AS "NameCategory",
    d.path_object AS "PathCategory",
    a.id_nomen AS "IdNomen",
    k.f_code AS "CodeNomen",
    ''::text AS "NameNomen",
    k.f_mod AS "ModNomen",
    m.id_object AS "IdMeasure",
    ''::text AS "NameMeasure",
    a.unit_price AS "UnitPrice",
    f.qty_before AS "QtyBefore",
    ((f.qty_before * a.unit_price))::numeric(19,4) AS "PriceBefore",
    f.qty_minus AS "QtyMinus",
    ((f.qty_minus * a.unit_price))::numeric(19,4) AS "PriceMinus",
    f.qty_after AS "QtyAfter",
    ((f.qty_after * a.unit_price))::numeric(19,4) AS "PriceAfter",
    a.f_inv_num AS "InvNum",
    a.f_rfid AS "RfidTag",
    a.f_bar AS "Barcode",
    a.f_code AS "CodeItem",
    ''::text AS "NameItem",
    ''::text AS "NoteItem",
    a.f_cell AS "CodeCell",
    (((a.id_mov)::text || '-'::text) || (a.id_item)::text) AS "Rank"
   FROM ((((((wms.w_item a
     JOIN wms.w_nomen k ON ((a.id_nomen = k.id_nomen)))
     JOIN xc.v_wms_cat_s2 d ON ((k.id_cat = d.id_object)))
     JOIN xc.c_measure m ON ((k.id_measure = m.id_object)))
     JOIN wms.mvcx f ON ((a.id_item = f.id_item)))
     JOIN wms.mvc g ON ((g.id_mov = f.id_mov)))
     JOIN wms.mv_main b ON ((g.id_mov = b.id_mov)))
  ORDER BY a.id_mov, d.path_object, k.id_nomen, a.flag_action, a.id_item;