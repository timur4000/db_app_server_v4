CREATE FUNCTION xn.text_hr_reg_start() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('HR_REGISTRATION_START', null); END; $$;