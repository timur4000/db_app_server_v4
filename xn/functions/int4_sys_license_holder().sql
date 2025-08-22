CREATE FUNCTION xn.int4_sys_license_holder() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('S_LICENSE_HOLDER', null); END; $$;