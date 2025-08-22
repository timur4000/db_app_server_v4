CREATE FUNCTION xm.f_trigger_check_code_of_object() RETURNS trigger
    LANGUAGE plpgsql
    AS $_$
DECLARE
    val TEXT := NEW.f_code;
BEGIN
    -- Разрешённые символы только: латиница, цифры, underscore
    IF val !~ '^[a-zA-Z0-9_]+$' THEN
        RAISE EXCEPTION 'Code column: Only Latin letters, numbers and underscores are allowed';
    END IF;

    -- Обязательный хотя бы один underscore
    IF position('_' in val) = 0 THEN
        RAISE EXCEPTION 'Code column: Must contain at least one "_" character';
    END IF;

    -- Запрещено две и более подряд underscores
    IF val LIKE '%\_\_%' THEN
        RAISE EXCEPTION 'Code column: Two or more "_" characters in a row are prohibited';
    END IF;

    RETURN NEW;
END;
$_$;