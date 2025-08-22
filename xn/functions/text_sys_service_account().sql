CREATE FUNCTION xn.text_sys_service_account() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('S_SERVICE_ACCOUNT', null); END; $$;