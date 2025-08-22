CREATE VIEW wms.v_contract_txt AS
 SELECT main_query.id_contract,
    main_query.id_lang,
    main_query.f_name,
    main_query.f_note
   FROM ( SELECT w_contract_txt.id_contract,
            w_contract_txt.id_lang,
            w_contract_txt.f_name,
            w_contract_txt.f_note
           FROM wms.w_contract_txt
          WHERE (w_contract_txt.id_contract > 0)) main_query
UNION
 SELECT 0 AS id_contract,
    system_languages.id_object AS id_lang,
    ''::text AS f_name,
    ''::text AS f_note
   FROM ( SELECT a_lang.id_object,
            a_lang.f_code,
            a_lang.f_rank,
            a_lang.f_tag,
            a_lang.f_priority
           FROM xm.a_lang
          WHERE (a_lang.id_object > 0)) system_languages
  ORDER BY 1, 2;