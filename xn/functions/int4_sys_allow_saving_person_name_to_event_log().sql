CREATE FUNCTION xn.int4_sys_allow_saving_person_name_to_event_log() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('S_ALLOW_SAVING_USERNAME_TO_EVENT_LOG', null); END; $$;