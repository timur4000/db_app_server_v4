CREATE FUNCTION wms.f_get_nomen_name(v_id_lang integer, v_id_nomen integer, v_add_measure boolean DEFAULT true) RETURNS text
    LANGUAGE plpgsql
    AS $$
DECLARE x_result TEXT; x_measure TEXT;
BEGIN

  SELECT "NameNomen", "NameMeasure" INTO  x_result, x_measure FROM wms.rs_nomen_v1(v_id_lang, v_id_nomen) ;

  x_result  := COALESCE(x_result, '');

  IF x_result = '' THEN
    RETURN x_result;
  END IF;

  IF v_add_measure  THEN
    x_result := x_result || ' (' || x_measure || ')';
  END IF;

  RETURN x_result;

END
$$;