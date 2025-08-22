CREATE FUNCTION xn.text_sys_access_key_lifetime_seconds() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('S_ACCESS_KEY_LIFETIME_SECONDS', null); END; $$;