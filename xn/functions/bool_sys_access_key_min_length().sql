CREATE FUNCTION xn.bool_sys_access_key_min_length() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('S_ACCESS_KEY_MIN_LENGTH', null); END; $$;