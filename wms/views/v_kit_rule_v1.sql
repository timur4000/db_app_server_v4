CREATE VIEW wms.v_kit_rule_v1 AS
 SELECT a."IdTypeKit",
    a."CodeTypeKit",
    b.id_rule AS "IdRuleKit",
    b.id_cat AS "IdCategory",
    b.id_nomen AS "IdNomen",
    b.qty_min AS "QtyMin",
    b.qty_max AS "QtyMax",
    b.id_lang AS "IdLanguage",
        CASE
            WHEN (b.id_lang = 0) THEN ''::text
            ELSE f.f_code
        END AS "CodeLanguage",
    b.name_nomen AS "RuleNameNomen",
    b.note_nomen AS "RuleNoteNomen",
    b.name_item AS "RuleNameItem",
    b.note_item AS "RuleNoteItem",
    ((((((b.rank_rule || '-'::text) || (b.id_cat)::text) || '-'::text) || (b.id_nomen)::text) || '-'::text) || (b.id_rule)::text) AS "Rank",
    b.rank_rule AS "Priority"
   FROM (((((wms.v_kit_type_v1 a
     JOIN wms.t_kit_rule b ON ((a."IdTypeKit" = b.id_type_kit)))
     JOIN wms.w_nomen c ON ((b.id_nomen = c.id_nomen)))
     JOIN xc.c_wms_cat d ON ((b.id_cat = d.id_object)))
     JOIN xc.c_measure e ON ((c.id_measure = e.id_object)))
     JOIN xm.a_lang f ON ((f.id_object = b.id_lang)))
  ORDER BY b.rank_rule, b.id_cat, b.id_nomen, b.id_rule;