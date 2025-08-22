CREATE FUNCTION xm.f_get_person_name(v_id_lang integer, v_id_person integer) RETURNS text
    LANGUAGE plpgsql
    AS $$
DECLARE v_name TEXT;
BEGIN

      SELECT person_sn || ' ' || person_fn || ' ' || person_pn INTO v_name FROM xm.h_person_txt WHERE id_lang = v_id_lang AND id_person = v_id_person;
      v_name := TRIM(COALESCE(v_name, ''::TEXT));
      RETURN v_name;

END;
$$;