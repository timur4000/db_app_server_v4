CREATE FUNCTION xn.bool_sys_license_holder() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('S_LICENSE_HOLDER', null); END; $$;