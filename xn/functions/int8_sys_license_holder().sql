CREATE FUNCTION xn.int8_sys_license_holder() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('S_LICENSE_HOLDER', null); END; $$;