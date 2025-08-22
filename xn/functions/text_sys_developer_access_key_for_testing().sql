CREATE FUNCTION xn.text_sys_developer_access_key_for_testing() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('S_DEVELOPER_ACCESS_KEY_FOR_TESTING', null); END; $$;