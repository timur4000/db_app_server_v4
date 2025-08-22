CREATE FUNCTION xn.text_hr_employee_is_late() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('HR_EMPLOYEE_IS_LATE_FOR_WORK', null); END; $$;