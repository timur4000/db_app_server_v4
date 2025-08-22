CREATE FUNCTION xn.int4_hr_work_day_first_part_end() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('HR_WORK_DAY_FIRST_PART_END', null); END; $$;