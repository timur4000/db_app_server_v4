CREATE FUNCTION ro.code_hr_report_attendance() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('hr_report_attendance'::TEXT); END; $$;