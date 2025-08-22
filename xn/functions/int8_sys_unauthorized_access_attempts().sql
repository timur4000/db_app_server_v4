CREATE FUNCTION xn.int8_sys_unauthorized_access_attempts() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('S_UNAUTHORIZED_ACCESS_ATTEMPTS', null); END; $$;