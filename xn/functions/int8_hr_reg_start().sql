CREATE FUNCTION xn.int8_hr_reg_start() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('HR_REGISTRATION_START', null); END; $$;