CREATE FUNCTION wms.au_function_prefixes(standard_prefixes_of_functions_of_wms_scheme text DEFAULT NULL::text) RETURNS text
    LANGUAGE plpgsql
    AS $$
DECLARE x_result TEXT;

BEGIN


 x_result := 
 '
 
 Стандарт использования префиксов для функций схемы wms:

 au - Функция содержит только текст комментария или описание стандарта.

 f  - Функция возвращает одно значение (Скалярная функция);

 js - Функция возвращает набор строк в формате JSON (RETURNS TEXT);

 qs - Функция возвращает набор строк для внутреннего использования. Имена столбцов должны быть без двойных кавычек в snake_case;

 qs - Функция возвращает набор строк для передачи клиентскому приложению. Имена столбцов должны быть в двойных кавычках в Pascal Case;
 
 '::TEXT;


  RETURN x_result;
END;
$$;