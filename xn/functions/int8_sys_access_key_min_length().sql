CREATE FUNCTION xn.int8_sys_access_key_min_length() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('S_ACCESS_KEY_MIN_LENGTH', null); END; $$;