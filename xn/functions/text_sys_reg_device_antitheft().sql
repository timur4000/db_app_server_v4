CREATE FUNCTION xn.text_sys_reg_device_antitheft() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('S_REGISTRATION_ANTITHEFT', null); END; $$;