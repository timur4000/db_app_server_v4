CREATE FUNCTION ro.is_hr_manager_of_unit(v_id_manager integer, v_id_unit integer) RETURNS boolean
    LANGUAGE plpgsql
    AS $$ 
  DECLARE 
    v_flag BOOLEAN := FALSE; i_unit1 INT4; i_unit2 INT4; x_unit1 TEXT; x_unit2 TEXT; x_line TEXT; 
  BEGIN ---- Функция показывает, имеет ли право менеджер по кадрам v_id_manager управлять учётной записью v_id_employee ---- 

     IF ro.is_hr_manager(v_id_manager) THEN RETURN FALSE; END IF;

     v_id_manager := fx.not_null(v_id_manager); v_id_unit := fx.not_null(v_id_employee);

     IF v_id_manager < 1 OR v_id_unit < 1 THEN
        RETURN FALSE;
     END IF;

     SELECT id_unit INTO i_unit1 FROM xm.h_person WHERE id_person > 0 and id_person = v_id_manager;
     SELECT id_unit INTO i_unit2 FROM xc.c_unit   WHERE id_object > 0 and id_object = v_id_unit;

     i_unit1 := fx.not_null(i_unit1); i_unit2 := fx.not_null(i_unit2);

     IF i_unit1 < 1 OR i_unit2 < 1 THEN
        RETURN FALSE;
     END IF;


     SELECT line_parent INTO x_line FROM xc.v_unit_s2 WHERE id_object = i_unit1;

     RETURN xm.f_where_parent_object(x_line, i_unit1, i_unit2); 

  END; 
  $$;