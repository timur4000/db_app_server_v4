CREATE FUNCTION xm.f_checksum_dictionary(v_id_lang integer, v_code_lang text) RETURNS text
    LANGUAGE plpgsql
    AS $$

 DECLARE 

 x_code TEXT := xm.f_get_code_lang(v_id_lang, v_code_lang);

BEGIN 

    RETURN ---- Контрольная сумма для таблицы "Словарь переводов" ENG ----
    
      (

      SELECT 

      x_code             || '-' || 

      COUNT(*)::TEXT     || '-' || 

      SUM("IdMsg")       || '-' || 

      fx.hash_sha_512( string_agg( "IdMsg" || CHR(1) || "CodeMsg" || CHR(1) || "TextEng" || CHR(1) || "TextMsg", CHR(10) ) ) AS "SHA-512" 

      FROM 

      xm.rs_dic(0, x_code)

      ORDER BY 1

      );

END;
$$;