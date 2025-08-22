CREATE FUNCTION xn.text_sys_unauthorized_access_attempts() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('S_UNAUTHORIZED_ACCESS_ATTEMPTS', null); END; $$;