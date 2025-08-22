CREATE FUNCTION fb.is_non_negative_numeric(v_string text) RETURNS boolean
    LANGUAGE plpgsql
    AS $_$
BEGIN
    -- Проверяем, содержит ли строка только цифры (0-9) с помощью регулярного выражения
    IF v_string ~ '^[0-9]+$' THEN
        RETURN TRUE;
    ELSE
        RETURN FALSE;
    END IF;
END;
$_$;