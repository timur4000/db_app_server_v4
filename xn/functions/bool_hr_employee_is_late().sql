CREATE FUNCTION xn.bool_hr_employee_is_late() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('HR_EMPLOYEE_IS_LATE_FOR_WORK', null); END; $$;