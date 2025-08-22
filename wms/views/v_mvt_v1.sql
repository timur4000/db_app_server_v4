CREATE VIEW wms.v_mvt_v1 AS
 SELECT a.id_mov AS "IdMov",
    h.id_person AS "IdPerson",
    f.id_object AS "IdLocation",
    f.f_code AS "CodeLocation",
    f.line_parent AS "LineLocation",
    f.path_object AS "PathLocation",
    g.id_object AS "IdDest",
    g.f_code AS "CodeDest",
    g.line_parent AS "LineDest",
    g.path_object AS "PathDest",
    h.d_mov AS "DateMov",
    fx.date_to_string_minutes(h.d_mov) AS "DateMovText",
    h.items_total AS "ItemsTotal",
    h.items_moved AS "ItemsMoved",
    (h.items_total - h.items_moved) AS "ItemsDraft",
    h.cost_total AS "CostTotal",
    h.cost_moved AS "CostMoved",
    (h.cost_total - h.cost_moved) AS "CostDraft",
    h.f_code AS "CodeMov",
    ((((fx.date_to_string_minutes(h.d_mov) || '-'::text) || f.path_object) || '-'::text) || (a.id_mov)::text) AS "Rank"
   FROM ((((wms.mvt a
     JOIN wms.mv_main h ON ((a.id_mov = h.id_mov)))
     JOIN xc.v_location_s2 f ON ((h.id_location = f.id_object)))
     JOIN xc.v_location_s2 g ON ((a.id_dest = g.id_object)))
     JOIN xm.h_person n ON ((n.id_person = h.id_person)))
  ORDER BY a.id_mov;