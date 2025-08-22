CREATE VIEW xm.v_attachment_image_v2 AS
 SELECT a1.id_collection,
    a1.id_object,
    a1.id_entity,
    e1.f_code AS code_entity,
    r1.id_reg,
    a1.id_reg AS id_reg_from_collection,
    row_number() OVER (PARTITION BY a1.id_object ORDER BY e1.id_entity, a1.id_object, a2.f_group, a2.id_type, a2.id_attachment) AS num_row_total,
    row_number() OVER (PARTITION BY a1.id_object, a2.f_group ORDER BY e1.id_entity, a1.id_object, a2.f_group, a2.id_type, a2.id_attachment) AS num_row_group,
    a2.id_attachment,
    a2.d_create,
    a2.id_creator,
    TRIM(BOTH FROM lower(a2.f_group)) AS code_group,
    a2.id_type,
    f1.f_code AS code_type,
    a2.f_name AS file_name,
    a2.f_ext AS file_ext,
    a4.id_file,
    a4.f_length
   FROM (((((( SELECT t_file_collection.id_collection,
            t_file_collection.id_object,
            t_file_collection.id_reg,
            t_file_collection.id_entity
           FROM xm.t_file_collection
          WHERE (t_file_collection.id_entity > 0)) a1
     JOIN xm.a_entity e1 ON ((a1.id_entity = e1.id_entity)))
     JOIN ( SELECT t_file_attachment.id_attachment,
            t_file_attachment.id_collection,
            t_file_attachment.id_file,
            t_file_attachment.id_type,
            t_file_attachment.d_create,
            t_file_attachment.f_ext,
            t_file_attachment.f_name,
            t_file_attachment.f_group,
            t_file_attachment.id_creator
           FROM xm.t_file_attachment
          WHERE (t_file_attachment.id_type = fn.file_type_image())) a2 ON ((a1.id_collection = a2.id_collection)))
     JOIN xc.c_file f1 ON ((a2.id_type = f1.id_object)))
     LEFT JOIN xm.t_file_data a4 ON ((a2.id_file = a4.id_file)))
     LEFT JOIN xm.a_reg r1 ON (((a1.id_entity = r1.id_entity) AND (a1.id_object = r1.id_object))))
  ORDER BY e1.id_entity, a1.id_object, a2.f_group, a2.id_type, a2.id_attachment;