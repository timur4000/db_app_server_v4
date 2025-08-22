CREATE FUNCTION xn.bool_sys_developer_access_key_for_testing() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('S_DEVELOPER_ACCESS_KEY_FOR_TESTING', null); END; $$;