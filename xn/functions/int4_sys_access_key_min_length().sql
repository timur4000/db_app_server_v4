CREATE FUNCTION xn.int4_sys_access_key_min_length() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('S_ACCESS_KEY_MIN_LENGTH', null); END; $$;