CREATE VIEW hr.v_person_image_id_file_v1 AS
 SELECT x1.id_object AS "IdPerson",
    a3.id_file AS "IdFile",
    a3.f_name AS "NameFile",
    a3.f_ext AS "ExtFile",
    a4.f_length AS "LengthFile",
    a4.file_priority AS "PriorityFile",
    row_number() OVER (PARTITION BY x1.id_object ORDER BY x1.id_object, a4.file_priority DESC, a3.id_file) AS "NumberFile"
   FROM ((( SELECT a1.id_object,
            a1.id_collection
           FROM (xm.t_file_collection a1
             JOIN xm.a_entity a2 ON ((a1.id_entity = a2.id_entity)))
          WHERE (a2.f_code = cx.entity_person())) x1
     JOIN ( SELECT t_file_attachment.id_file,
            t_file_attachment.id_collection,
            t_file_attachment.f_name,
            t_file_attachment.f_ext
           FROM xm.t_file_attachment
          WHERE (t_file_attachment.id_type = fn.file_type_image())) a3 ON ((x1.id_collection = a3.id_collection)))
     JOIN ( SELECT t_file_data.id_file,
            t_file_data.f_length,
                CASE
                    WHEN ((t_file_data.f_length >= 5001) AND (t_file_data.f_length <= 10000)) THEN 995
                    WHEN ((t_file_data.f_length >= 10001) AND (t_file_data.f_length <= 20000)) THEN 998
                    WHEN ((t_file_data.f_length >= 20001) AND (t_file_data.f_length <= 40000)) THEN 999
                    WHEN ((t_file_data.f_length >= 40001) AND (t_file_data.f_length <= 60000)) THEN 997
                    WHEN ((t_file_data.f_length >= 60001) AND (t_file_data.f_length <= 99000)) THEN 996
                    WHEN ((t_file_data.f_length >= 99001) AND (t_file_data.f_length <= 999999)) THEN (100 - (t_file_data.f_length / 10000))
                    ELSE 0
                END AS file_priority
           FROM xm.t_file_data) a4 ON ((a3.id_file = a4.id_file)))
  ORDER BY x1.id_object, (row_number() OVER (PARTITION BY x1.id_object ORDER BY x1.id_object, a4.file_priority DESC, a3.id_file));