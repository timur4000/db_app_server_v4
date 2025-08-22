CREATE FUNCTION xm.f_checksum_dictionary_main() RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN 

    RETURN ---- Контрольная сумма для таблицы "Словарь переводов" ENG ----
    
      (
      SELECT 
      COUNT(*) || '-' || SUM("IdMsg") || '-' || fx.hash_sha_512( string_agg( "IdMsg" || CHR(1) || "CodeMsg" || CHR(1) || "Eng", CHR(10) ) ) AS "SHA-512" 
      FROM 
      xm.v_dic_eng
      ORDER BY 1
      );

END;
$$;