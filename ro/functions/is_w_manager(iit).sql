CREATE FUNCTION ro.is_w_manager(v_id_person integer, v_id_location integer, v_privilege text) RETURNS boolean
    LANGUAGE plpgsql
    AS $$ 

DECLARE ---- Данная функция показывает наличие разрешения на определённое действие в системе WAREHOUSE MANAGEMENT ----

v_id_permission    INTEGER;
x_line_location    TEXT;
x_line_permission  TEXT;

x_result           BOOLEAN;

BEGIN  

IF EXISTS( SELECT * FROM xm.k_permissions_wms WHERE id_person = v_id_person AND id_location = v_id_location AND id_permission = v_id_permission AND id_status IN ( cn.status_locked(), cn.status_deleted() ) ) THEN
  RETURN FALSE; ---- Явный запрет (статусы ЗАБЛОКИРОВАН или УДАЛЁН). Действует ТОЛЬКО без учёта иерархии ----
END IF;

IF ro.is_w_chief(v_id_person) THEN
  RETURN TRUE; ---- Явное разрешение ----
END IF;

SELECT id_object   INTO v_id_permission   FROM xc.c_permission     WHERE f_code    = v_privilege;

SELECT line_parent INTO x_line_location   FROM xc.v_location_s2    WHERE id_object = v_id_location;
SELECT line_parent INTO x_line_permission FROM xc.v_permission_s2  WHERE id_object = v_id_permission;


 x_result := 
   EXISTS
   (
     select * from xm.v_permissions_wms a1

     inner join xc.v_location_s2        a2 ON a1.id_location   = a2.id_object

     inner join xc.v_permission_s2      a3 ON a1.id_permission = a3.id_object

     WHERE
       
       a1.id_person     = v_id_person
       AND
       x_line_location    ILIKE (a2.line_parent || '%')
       AND
       x_line_permission  ILIKE (a3.line_parent || '%')
   );

   
RETURN x_result;

END; $$;