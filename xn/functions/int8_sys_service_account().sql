CREATE FUNCTION xn.int8_sys_service_account() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN (-1); /*  THIS FUNCTION IS DEPRECATED ---- xn.f_get_int8_value('S_SERVICE_ACCOUNT', null); */ END; $$;