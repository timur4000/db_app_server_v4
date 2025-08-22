CREATE FUNCTION xm.f_get_id_lang(v_code_lang text) RETURNS integer
    LANGUAGE plpgsql
    AS $$
BEGIN

    RETURN xm.f_get_id_lang(0, v_code_lang);

END;
$$;