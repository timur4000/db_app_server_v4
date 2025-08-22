CREATE FUNCTION xn.int4_hr_reg_start() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('HR_REGISTRATION_START', null); END; $$;