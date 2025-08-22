CREATE VIEW wms.v_nomen_v1 AS
 SELECT a.id_nomen AS "IdNomen",
    a.id_cat AS "IdCategory",
    a.id_book AS "IdBook",
    a.id_asset AS "IdAsset",
    a.id_measure AS "IdMeasure",
    a.f_bar AS "Barcode",
    a.f_art AS "Article",
    a.f_mod AS "ModNomen",
    a.f_code AS "CodeNomen",
    a.f_cell AS "CodeCell",
    b.path_object AS "PathCategory",
    b.level_object AS "LevelCategory",
    b.line_parent AS "ParentCategory",
    g.f_code AS "CodeBook",
    d.f_code AS "CodeAsset",
    f.f_code AS "CodeMeasure",
        CASE
            WHEN (d.f_code ~~* '%separable%'::text) THEN 1
            ELSE 0
        END AS "Sep",
        CASE
            WHEN (d.f_code ~~* '%separable_real%'::text) THEN 1
            ELSE 0
        END AS "SepReal",
        CASE
            WHEN (d.f_code ~~* '%separable_int%'::text) THEN 1
            ELSE 0
        END AS "SepInt",
    ((((((((b.path_object || '-'::text) || a.f_art) || '-'::text) || a.f_code) || '-'::text) || a.f_mod) || '-'::text) || (a.id_nomen)::text) AS "RankNomen"
   FROM ((((wms.w_nomen a
     JOIN xc.v_wms_cat_s2 b ON ((a.id_cat = b.id_object)))
     JOIN xc.c_asset d ON ((a.id_asset = d.id_object)))
     JOIN xc.c_measure f ON ((a.id_measure = f.id_object)))
     JOIN xc.c_ledger g ON ((a.id_book = g.id_object)))
  ORDER BY b.path_object, a.f_code;