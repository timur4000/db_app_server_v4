CREATE FUNCTION xm.f_locations_to_browse(v_id_person integer) RETURNS TABLE(id_location_allowed integer)
    LANGUAGE plpgsql
    AS $$

DECLARE ---- Данная функция получает список ID всех складов на просмотр которых имеет право данная персона ----

 vi_active      integer := cn.status_active();
 vi_permission1 integer := (SELECT id_object FROM xc.c_permission WHERE f_code = cx.ro_wms_manager());
 vi_permission2 integer := (SELECT id_object FROM xc.c_permission WHERE f_code = cx.ro_wms_browse());

 user_has_a_role_to_browse_all_the_warehouses boolean := 
   
   ro.is_w_chief(v_id_person) OR 
   ro.is_deputy(v_id_person)  OR 
   ro.is_auditor(v_id_person);
  
BEGIN 
 
IF user_has_a_role_to_browse_all_the_warehouses THEN

  ---- Если персона обладает разрешением "CHIEF WAREHOUSE MANAGER" (или даже более крутыми), тогда все склады этой персоне автоматически доступны для просмотра ----
  RETURN QUERY SELECT id_object FROM xc.c_location WHERE id_object > 0;
  
RETURN; END IF;
    
/*

В данной информационной системе действует ПРАВИЛО:

Доступ к складам осуществляется с помощью таблицы xm.k_permissions_wms с учётом ВЛОЖЕННОСТИ складов и привилегий.

Явный запрет на доступ к складам осуществляется с помощью таблицы xm.k_permissions_wms БЕЗ учёта ВЛОЖЕННОСТИ складов и привилегий.
То есть для запрета необходимо явно указать какой именно склад попадает под запрет (без вложенности) и какая именно привилегия попадает под запрет (без вложенности).

*/


RETURN QUERY 

SELECT DISTINCT id_object as id_location_allowed FROM
(
SELECT a2.id_object
FROM
  (SELECT id_location FROM xm.v_permissions_wms WHERE id_person = v_id_person AND (id_permission = vi_permission1 OR id_permission = vi_permission2)) a1
INNER JOIN xc.v_location_s2 a2
  ON xm.f_line_parent(a1.id_location, a2.line_parent)
) main_list

LEFT JOIN 
  (  
  
  /*
  Здесь нужно помнить бизнес-правило:
  Запрещать в явном виде можно любую локацию (которая имеет потомков и которая не имеет потомков),
  но запрещать привилегию можно только ту, которая в иерархии привилегий не имеет потомков.
  */
    
  select id_location FROM xm.k_permissions_wms WHERE id_person = v_id_person AND id_status != vi_active AND id_permission = vi_permission2
  ) locked_warehouses 
  ON main_list.id_object = locked_warehouses.id_location

WHERE main_list.id_object > 0 AND locked_warehouses.id_location IS NULL; ---- Не должно быть складов у которых указано явное запрещение на просмотр

END;

$$;