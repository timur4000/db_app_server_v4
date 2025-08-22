CREATE VIEW wms.v_contract_v1 AS
 SELECT a.id_contract AS "IdContract",
    a.id_type AS "IdTypeContract",
    a.d_start AS "DateStart",
    a.d_end AS "DateEnd",
    b.f_code AS "CodeTypeContract",
    a.f_code AS "CodeContract",
    a.id_agent AS "IdAgent",
    f.f_code AS "CodeAgent",
    a.price AS "Price",
    a.id_currency AS "IdCurrency",
    g.f_code AS "CodeCurrency",
        CASE
            WHEN (h.id_contract IS NULL) THEN 0
            ELSE 1
        END AS "FlagBatch",
    ((((
        CASE
            WHEN (a.id_contract < 1) THEN '0'::text
            ELSE '1'::text
        END || '-'::text) || "left"((a.d_start)::text, 10)) || '-'::text) || ((1000000000 + a.id_contract))::text) AS "Rank"
   FROM ((((wms.w_contract a
     JOIN xc.c_type_contract b ON ((a.id_type = b.id_object)))
     JOIN xc.c_contractor f ON ((a.id_agent = f.id_object)))
     JOIN xc.c_currency g ON ((a.id_currency = g.id_object)))
     LEFT JOIN ( SELECT DISTINCT w_batch.id_contract
           FROM wms.w_batch
          ORDER BY w_batch.id_contract) h ON ((a.id_contract = h.id_contract)))
  ORDER BY a.d_start, a.id_agent, a.id_contract;