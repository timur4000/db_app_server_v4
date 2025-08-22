CREATE VIEW wms.v_item_batch_out AS
 SELECT a.id_item AS "IdItem",
    c.id_batch AS "IdBatch2",
    y.id_agent AS "IdAgent2",
        CASE
            WHEN (c.id_batch = 0) THEN ''::text
            ELSE x.f_code
        END AS "CodeBatch2",
    fx.two_dates_or_one((x.d_start)::date, (x.d_end)::date, (c.id_batch = 0)) AS "DateBatch2",
    y.id_contract AS "IdContract2",
        CASE
            WHEN (y.id_contract = 0) THEN ''::text
            ELSE y.f_code
        END AS "CodeContract2",
        CASE
            WHEN (f.id_object = 0) THEN ''::text
            ELSE f.f_code
        END AS "CodeAgent2"
   FROM (((((wms.w_item a
     JOIN wms.mvcx b ON ((a.id_item = b.id_item)))
     JOIN wms.mvc c ON ((b.id_mov = c.id_mov)))
     JOIN wms.w_batch x ON ((c.id_batch = x.id_batch)))
     JOIN wms.w_contract y ON ((x.id_contract = y.id_contract)))
     JOIN xc.c_contractor f ON ((f.id_object = y.id_agent)))
  ORDER BY b.id_mov, a.id_item;