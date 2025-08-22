CREATE FUNCTION xn.int4_hr_employee_is_late() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('HR_EMPLOYEE_IS_LATE_FOR_WORK', null); END; $$;