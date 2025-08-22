CREATE FUNCTION xn.bool_sys_access_key_lifetime_seconds() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('S_ACCESS_KEY_LIFETIME_SECONDS', null); END; $$;