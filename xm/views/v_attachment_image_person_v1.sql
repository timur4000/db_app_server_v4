CREATE VIEW xm.v_attachment_image_person_v1 AS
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
    b.f_group,
    f.f_length,
    row_number() OVER (PARTITION BY a.id_object ORDER BY b.id_file) AS file_num,
        CASE
            WHEN ((f.f_length >= 10001) AND (f.f_length <= 30000)) THEN 100
            WHEN ((f.f_length >= 30001) AND (f.f_length <= 50000)) THEN 999
            WHEN ((f.f_length >= 50001) AND (f.f_length <= 70000)) THEN 998
            WHEN ((f.f_length >= 4001) AND (f.f_length <= 10000)) THEN 997
            WHEN ((f.f_length >= 70001) AND (f.f_length <= 999999)) THEN (100 - (f.f_length / 10000))
            ELSE 0
        END AS file_priority
   FROM (((xm.t_file_collection a
     JOIN xm.t_file_attachment b ON ((a.id_collection = b.id_collection)))
     JOIN ( SELECT a_entity.id_entity,
            a_entity.max_nesting,
            a_entity.f_rank,
            a_entity.f_code,
            a_entity.f_group,
            a_entity.f_section,
            a_entity.f_table,
            a_entity.f_tag,
            a_entity.f_read_only,
            a_entity.f_desc,
            a_entity.f_service,
            a_entity.flag_insert,
            a_entity.flag_update,
            a_entity.flag_delete
           FROM xm.a_entity
          WHERE (a_entity.f_code = cx.entity_person())) e ON ((a.id_entity = e.id_entity)))
     JOIN ( SELECT t_file_data.id_file,
            t_file_data.f_length
           FROM xm.t_file_data) f ON ((b.id_file = f.id_file)))
  WHERE (b.id_type = fn.file_type_image())
  ORDER BY e.f_code, a.id_object, b.id_attachment;