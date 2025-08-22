CREATE FUNCTION xn.int8_hr_work_day_first_part_start() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('HR_WORK_DAY_FIRST_PART_START', null); END; $$;