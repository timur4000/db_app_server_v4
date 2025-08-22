CREATE FUNCTION fb.comma_separated_integers(v_comma_separated_integers text, v_can_be_empty boolean DEFAULT true) RETURNS boolean
    LANGUAGE plpgsql
    AS $_$ 

DECLARE  ---- Comma separated positive integer numbers ----

x_result BOOLEAN := FALSE;

BEGIN 

    IF v_can_be_empty AND v_comma_separated_integers = '' THEN
        x_result := TRUE;
        RETURN x_result;
    END IF;
 
    IF v_can_be_empty = FALSE AND v_comma_separated_integers = '' THEN
        x_result := FALSE;
    ELSE
        x_result := v_comma_separated_integers ~ '^\d+(,\d+)*$';
    END IF;
 
    RETURN x_result;

END;
$_$;