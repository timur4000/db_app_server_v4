CREATE FUNCTION fn.int8_to_int4(input_value bigint, default_value integer DEFAULT 0) RETURNS integer
    LANGUAGE plpgsql
    AS $$
DECLARE
    min_integer INTEGER := -2147483648; -- Минимальное значение для INTEGER
    max_integer INTEGER := 2147483647;  -- Максимальное значение для INTEGER
BEGIN
    -- Проверка, входит ли число в границы типа INTEGER
    IF input_value < min_integer OR input_value > max_integer THEN
        RETURN default_value; -- Возврат default_value, если выход за пределы
    ELSE
        RETURN input_value::INTEGER; -- Преобразование в INTEGER
    END IF;
END;
$$;