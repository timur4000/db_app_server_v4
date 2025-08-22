CREATE FUNCTION xn.bool_sys_service_account() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('S_SERVICE_ACCOUNT', null); END; $$;