CREATE FUNCTION xn.text_sys_license_holder() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('S_LICENSE_HOLDER', null); END; $$;