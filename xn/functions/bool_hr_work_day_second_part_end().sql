CREATE FUNCTION xn.bool_hr_work_day_second_part_end() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('HR_WORK_DAY_SECOND_PART_END', null); END; $$;