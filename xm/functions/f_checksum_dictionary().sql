CREATE FUNCTION xm.f_checksum_dictionary() RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN 

    RETURN ---- Контрольная сумма для таблицы "Словарь переводов" ----
    
      (
      SELECT 
      COUNT(*) || '-' || fx.hash_sha_512( string_agg( "IdMsg" || CHR(1) || "CodeMsg" || CHR(1) || "Eng" || CHR(1) || "Rus" || CHR(1) || "Tuk", CHR(10) ) ) AS "SHA-512" 
      FROM 
      xm.v_dic_txt 
      ORDER BY 1
      );

END;
$$;