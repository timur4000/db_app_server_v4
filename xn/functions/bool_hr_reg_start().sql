CREATE FUNCTION xn.bool_hr_reg_start() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('HR_REGISTRATION_START', null); END; $$;