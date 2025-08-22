CREATE VIEW wms.v_kit_v1 AS
 SELECT a.id_kit AS "IdKit",
    a.id_type_kit AS "IdTypeKit",
    a.id_location AS "IdLocation",
    a.id_unit AS "IdUnit",
    a.id_person1 AS "IdPerson1",
    a.id_person2 AS "IdPerson2",
    b.f_code AS "CodeLocation",
    c.f_code AS "CodeUnit",
    k.f_code AS "CodeTypeKit",
    ((((((((k.path_object || '-'::text) || b.id_object) || '-'::text) || c.id_object) || '-'::text) || a.f_code) || '-'::text) || (a.id_kit)::text) AS "Rank"
   FROM (((((((((wms.t_kit a
     JOIN xc.c_unit c ON ((a.id_unit = c.id_object)))
     JOIN xc.c_location b ON ((a.id_location = b.id_object)))
     JOIN xm.h_person u1 ON ((a.id_person1 = u1.id_person)))
     JOIN xm.h_person u2 ON ((a.id_person2 = u2.id_person)))
     JOIN xc.c_unit e1 ON ((e1.id_object = u1.id_unit)))
     JOIN xc.c_unit e2 ON ((e2.id_object = u2.id_unit)))
     JOIN xc.c_position p1 ON ((p1.id_object = u1.id_pos)))
     JOIN xc.c_position p2 ON ((p2.id_object = u2.id_pos)))
     JOIN xc.v_kit_s2 k ON ((a.id_type_kit = k.id_object)))
  ORDER BY k.path_object, b.id_object, c.id_object, a.f_code, a.id_kit;