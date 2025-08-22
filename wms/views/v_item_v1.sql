CREATE VIEW wms.v_item_v1 AS
 SELECT a.id_mov AS "IdMov",
    a.id_mov_last AS "IdMovLast",
    a.id_item AS "IdItem",
    a.flag_arrival AS "FlagArrival",
    a.flag_action AS "FlagReady",
    a.d_create AS "DateCreate",
    a.d_item AS "DateItem",
    a.sep_real AS "SepReal",
    a.sep_int AS "SepInt",
    (sign(((a.sep_real + a.sep_int))::double precision))::integer AS "FlagSep",
    a.id_location AS "IdLocation",
    k.id_cat AS "IdCategory",
    d.line_parent AS "LineCategory",
    d.path_object AS "PathCategory",
    a.id_nomen AS "IdNomen",
    k.f_code AS "CodeNomen",
    k.f_mod AS "ModNomen",
    m.id_object AS "IdMeasure",
    a.unit_price AS "UnitPrice",
    a.qty_start AS "Qty1",
    ((a.qty_start * a.unit_price))::numeric(19,4) AS "Price1",
    a.qty_current AS "Qty2",
    ((a.qty_current * a.unit_price))::numeric(19,4) AS "Price2",
    a.f_inv_num AS "InvNum",
    a.f_rfid AS "RfidTag",
    a.f_bar AS "Barcode",
    a.f_code AS "CodeItem",
    a.f_cell AS "CodeCell",
    COALESCE(t.id_kit, (0)::bigint) AS "IdKit",
    ((((d.path_object || '-'::text) || (a.id_nomen)::text) || '-'::text) || a.f_inv_num) AS "Rank"
   FROM (((((wms.w_item a
     JOIN wms.w_nomen k ON ((a.id_nomen = k.id_nomen)))
     JOIN xc.v_wms_cat_s2 d ON ((k.id_cat = d.id_object)))
     JOIN xc.c_measure m ON ((k.id_measure = m.id_object)))
     JOIN xc.c_location w ON ((a.id_location = w.id_object)))
     LEFT JOIN wms.t_kit_item t ON ((a.id_item = t.id_item)))
  ORDER BY a.id_location, d.path_object, k.id_nomen, a.flag_arrival, a.flag_action DESC, a.f_inv_num;