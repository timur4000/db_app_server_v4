CREATE FUNCTION fd.get_date_from_string(v_text_input text, v_default_value date) RETURNS date
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_result DATE;
BEGIN

    BEGIN
        v_result := v_text_input::DATE;
    EXCEPTION
        WHEN others THEN
            v_result := v_default_value;
    END;

    RETURN v_result;
END;
$$;