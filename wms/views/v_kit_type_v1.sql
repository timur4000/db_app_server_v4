CREATE VIEW wms.v_kit_type_v1 AS
 SELECT a.id_object AS "IdTypeKit",
    a.id_parent AS "IdParent",
    a.id_reg AS "IdReg",
    a.f_code AS "CodeTypeKit",
    a.path_object AS "PathObject",
    a.level_object AS "LevelObject",
    a.line_parent AS "LineParent",
    COALESCE(b.count_rules, (0)::bigint) AS "CountRules",
    COALESCE(c.count_kits, (0)::bigint) AS "CountKits",
    COALESCE(d.count_items, (0)::bigint) AS "CountItems"
   FROM (((xc.v_kit_s2 a
     LEFT JOIN ( SELECT t_kit_rule.id_type_kit,
            count(*) AS count_rules
           FROM wms.t_kit_rule
          GROUP BY t_kit_rule.id_type_kit) b ON ((a.id_object = b.id_type_kit)))
     LEFT JOIN ( SELECT t_kit.id_type_kit,
            count(*) AS count_kits
           FROM wms.t_kit
          GROUP BY t_kit.id_type_kit) c ON ((a.id_object = c.id_type_kit)))
     LEFT JOIN ( SELECT k1.id_type_kit,
            count(*) AS count_items
           FROM (wms.t_kit k1
             JOIN wms.t_kit_item k2 ON ((k1.id_kit = k2.id_kit)))
          GROUP BY k1.id_type_kit) d ON ((a.id_object = d.id_type_kit)))
  ORDER BY a.path_object;