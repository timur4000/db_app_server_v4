CREATE FUNCTION xn.int8_hr_employee_is_late() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('HR_EMPLOYEE_IS_LATE_FOR_WORK', null); END; $$;