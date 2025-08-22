CREATE FUNCTION xc.f_descendants(v_code_entity text, v_id_parent integer, v_include_parent boolean DEFAULT false) RETURNS TABLE(id_descendant integer)
    LANGUAGE plpgsql
    AS $$

DECLARE
 
 x_substring TEXT := '%;' || v_id_parent::TEXT || ';%';

BEGIN ---- Выборка всех потомков (прямых и не прямых) данного родителя ----

RETURN QUERY 

select id_object FROM xc.f_select_v2(v_code_entity) 

WHERE 

line_parent ILIKE x_substring

AND 

(

  (v_include_parent)

  OR

  (v_include_parent = FALSE AND id_object != v_id_parent)

);


END;

$$;