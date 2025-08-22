CREATE FUNCTION fb.string_contains_all_substrings(v_text text, VARIADIC v_array text[]) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_substring TEXT; ---- Функция вернёт TRUE если данный текст содержит все указанные подстроки; иначе вернёт FALSE ----
BEGIN
    FOREACH v_substring IN ARRAY v_array LOOP
        IF v_text NOT ILIKE '%' || v_substring || '%' THEN
            RETURN false;
        END IF;
    END LOOP;
    RETURN true;
END;
$$;