CREATE FUNCTION xn.text_hr_work_day_second_part_start() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('HR_WORK_DAY_SECOND_PART_START', null); END; $$;