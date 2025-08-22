CREATE FUNCTION xn.int4_sys_service_account() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN (-1); /*  THIS FUNCTION IS DEPRECATED ---- xn.f_get_int4_value('S_SERVICE_ACCOUNT', null); */ END; $$;