CREATE FUNCTION xn.int4_sys_unauthorized_access_attempts() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('S_UNAUTHORIZED_ACCESS_ATTEMPTS', null); END; $$;