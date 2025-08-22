CREATE VIEW xm.v_attachment_v1 AS
 SELECT a.id_collection,
    e.f_code AS code_entity,
    a.id_object,
    a.id_reg,
    b.id_attachment,
    b.id_file,
    b.id_type,
    b.d_create,
    b.f_name,
    b.f_ext,
    b.f_group
   FROM ((xm.t_file_collection a
     JOIN xm.t_file_attachment b ON ((a.id_collection = b.id_collection)))
     JOIN xm.a_entity e ON ((a.id_entity = e.id_entity)))
  ORDER BY e.f_code, a.id_object, b.id_attachment;