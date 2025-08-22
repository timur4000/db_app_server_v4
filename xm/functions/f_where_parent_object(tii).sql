CREATE FUNCTION xm.f_where_parent_object(v_path text, v_id_parent integer, v_id_object integer) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
DECLARE  ---- Using LineParent property. Example: v_path = ;7000;7100;7140;7145;   v_id_parent = 7100       v_id_object = 7145 ---- 

  A INTEGER;
  B INTEGER;

  x1 TEXT := ';' || v_id_parent || ';';
  x2 TEXT := ';' || v_id_object || ';';
  
  x_error TEXT;
  
BEGIN

  IF (v_path ilike '%=%') OR (v_path ilike '%-%') THEN
    x_error := 'Function xm.f_where_parent_object; v_path = '  || fx.text_or_null(v_path) || 
               '; v_id_parent = '                              || fx.text_or_null(v_id_parent) ||
               '; v_id_object = '                              || fx.text_or_null(v_id_object); 
    RAISE EXCEPTION  'Hey developer! You must use "LineParent" property for this function, not "PathObject" property! ' USING HINT = x_error;
  END IF;
  

  IF (v_id_parent <= 0) THEN RETURN TRUE; END IF;

  A := POSITION(x1 IN v_path);
  B := POSITION(x2 IN v_path);

  RETURN (A > 0 AND B >= A);

END;

$$;