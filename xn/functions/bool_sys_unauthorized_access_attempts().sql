CREATE FUNCTION xn.bool_sys_unauthorized_access_attempts() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('S_UNAUTHORIZED_ACCESS_ATTEMPTS', null); END; $$;