CREATE VIEW wms.v_batch_v1 AS
 SELECT a.id_batch AS "IdBatch",
    a.f_code AS "CodeBatch",
    a.d_start AS "DateStart",
    a.d_end AS "DateEnd",
    d.id_object AS "IdMan",
    d.f_code AS "CodeMan",
    b."IdAgent",
    b."CodeAgent",
    b."IdTypeContract",
    b."CodeTypeContract",
    b."IdContract",
    b."CodeContract",
    ((((((1000000000 + b."IdContract"))::text || '-'::text) || fx.date_to_string_minutes(a.d_start)) || '-'::text) || ((1000000000 + a.id_batch))::text) AS "Rank"
   FROM ((wms.w_batch a
     JOIN wms.v_contract_v1 b ON ((a.id_contract = b."IdContract")))
     JOIN xc.c_manufacturer d ON ((a.id_man = d.id_object)))
  ORDER BY a.d_start, a.id_man, a.id_batch;