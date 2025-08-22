CREATE VIEW wms.v_mva_v1 AS
 SELECT a.id_mov AS "IdMov",
    h.id_person AS "IdPerson",
    h.id_location AS "IdLocation",
    b.f_code AS "CodeLocation",
    b.line_parent AS "LineLocation",
    b.path_object AS "PathLocation",
    h.d_mov AS "DateMov",
    fx.date_to_string_minutes(h.d_mov) AS "DateMovText",
    h.items_total AS "ItemsTotal",
    h.items_moved AS "ItemsMoved",
    (h.items_total - h.items_moved) AS "ItemsDraft",
    h.cost_total AS "CostTotal",
    h.cost_moved AS "CostMoved",
    (h.cost_total - h.cost_moved) AS "CostDraft",
    f.id_contract AS "IdContract",
        CASE
            WHEN (f.id_contract < 1) THEN ''::text
            ELSE f.f_code
        END AS "CodeContract",
    a.id_batch AS "IdBatch",
        CASE
            WHEN (a.id_batch < 1) THEN ''::text
            ELSE d.f_code
        END AS "CodeBatch",
    h.f_code AS "CodeMov",
    g.id_object AS "IdMan",
        CASE
            WHEN (g.id_object < 1) THEN ''::text
            ELSE g.f_code
        END AS "CodeMan",
    k.id_object AS "IdAgent",
        CASE
            WHEN (k.id_object < 1) THEN ''::text
            ELSE k.f_code
        END AS "CodeAgent",
    ((((fx.date_to_string_minutes(h.d_mov) || '-'::text) || b.path_object) || '-'::text) || (a.id_mov)::text) AS "Rank"
   FROM (((((((wms.mva a
     JOIN wms.mv_main h ON ((a.id_mov = h.id_mov)))
     JOIN wms.w_batch d ON ((a.id_batch = d.id_batch)))
     JOIN wms.w_contract f ON ((d.id_contract = f.id_contract)))
     JOIN xc.v_location_s2 b ON ((h.id_location = b.id_object)))
     JOIN xc.c_manufacturer g ON ((g.id_object = d.id_man)))
     JOIN xc.c_contractor k ON ((k.id_object = f.id_agent)))
     JOIN xm.h_person n ON ((n.id_person = h.id_person)))
  ORDER BY a.id_mov;