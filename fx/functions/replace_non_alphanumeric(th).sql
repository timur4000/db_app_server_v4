CREATE FUNCTION fx.replace_non_alphanumeric(v_input text, v_separator character DEFAULT '-'::bpchar) RETURNS text
    LANGUAGE plpgsql IMMUTABLE
    AS $$
DECLARE 

x TEXT := TRIM(regexp_replace(v_input, '[^[:alnum:]]', ' ', 'g'));	

BEGIN

	x := regexp_replace(x, '\s+', ' ', 'g');
	RETURN REPLACE(x, ' ', v_separator);

END;
$$;