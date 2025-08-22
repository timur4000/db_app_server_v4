CREATE VIEW wms.v_item_batch_in AS
 SELECT a.id_item AS "IdItem",
    b.id_batch AS "IdBatch",
    g.id_object AS "IdMan",
    f.id_object AS "IdAgent",
        CASE
            WHEN (b.id_batch = 0) THEN ''::text
            ELSE x.f_code
        END AS "CodeBatch",
    fx.two_dates_or_one((x.d_start)::date, (x.d_end)::date, (b.id_batch = 0)) AS "DateBatch",
    y.id_contract AS "IdContract",
        CASE
            WHEN (y.id_contract = 0) THEN ''::text
            ELSE y.f_code
        END AS "CodeContract",
        CASE
            WHEN (f.id_object = 0) THEN ''::text
            ELSE f.f_code
        END AS "CodeAgent",
        CASE
            WHEN (g.id_object = 0) THEN ''::text
            ELSE g.f_code
        END AS "CodeMan"
   FROM (((((wms.w_item a
     JOIN wms.mva b ON ((a.id_mov = b.id_mov)))
     JOIN wms.w_batch x ON ((b.id_batch = x.id_batch)))
     JOIN wms.w_contract y ON ((x.id_contract = y.id_contract)))
     JOIN xc.c_contractor f ON ((f.id_object = y.id_agent)))
     JOIN xc.c_manufacturer g ON ((g.id_object = x.id_man)))
  ORDER BY b.id_mov, a.id_item;