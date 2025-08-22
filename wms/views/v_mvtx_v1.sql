CREATE VIEW wms.v_mvtx_v1 AS
 SELECT f.id_row AS "IdRow",
    f.id_mov AS "IdMov",
    a.id_mov_last AS "IdMovLast",
    a.id_item AS "IdItem",
    f.flag_action AS "FlagReady",
    a.d_create AS "DateCreate",
    a.d_item AS "DateItem",
    a.sep_real AS "SepReal",
    a.sep_int AS "SepInt",
    (sign(((a.sep_real + a.sep_int))::double precision))::integer AS "FlagSep",
    k.id_cat AS "IdCategory",
    d.path_object AS "PathCategory",
    a.id_nomen AS "IdNomen",
    k.f_code AS "CodeNomen",
    k.f_mod AS "ModNomen",
    m.id_object AS "IdMeasure",
    a.unit_price AS "UnitPrice",
    f.qty_item AS "QtyTransfer",
    ((f.qty_item * a.unit_price))::numeric(19,4) AS "PriceTransfer",
    a.qty_current AS "Qty2",
    ((a.qty_current * a.unit_price))::numeric(19,4) AS "Price2",
    a.f_inv_num AS "InvNum",
    a.f_rfid AS "RfidTag",
    a.f_bar AS "Barcode",
    a.f_code AS "CodeItem",
    a.f_cell AS "CodeCell",
    w.f_code AS "CodeLocation",
    (((((((((a.id_mov)::text || '-'::text) || d.path_object) || '-'::text) || (a.id_nomen)::text) || '-'::text) || (a.flag_action)::text) || '-'::text) || a.f_inv_num) AS "Rank"
   FROM (((((((wms.w_item a
     JOIN wms.w_nomen k ON ((a.id_nomen = k.id_nomen)))
     JOIN xc.v_wms_cat_s2 d ON ((k.id_cat = d.id_object)))
     JOIN xc.c_measure m ON ((k.id_measure = m.id_object)))
     JOIN wms.mvtx f ON ((a.id_item = f.id_item)))
     JOIN wms.mvt g ON ((g.id_mov = f.id_mov)))
     JOIN wms.mv_main b ON ((a.id_mov = b.id_mov)))
     JOIN xc.c_location w ON ((a.id_location = w.id_object)))
  ORDER BY a.id_mov, d.path_object, a.id_nomen, a.flag_action, a.id_item;