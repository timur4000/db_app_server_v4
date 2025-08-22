CREATE FUNCTION xn.text_sys_access_key_min_length() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('S_ACCESS_KEY_MIN_LENGTH', null); END; $$;