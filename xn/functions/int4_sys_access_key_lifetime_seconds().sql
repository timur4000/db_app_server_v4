CREATE FUNCTION xn.int4_sys_access_key_lifetime_seconds() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('S_ACCESS_KEY_LIFETIME_SECONDS', null); END; $$;