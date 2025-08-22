CREATE FUNCTION wms.f_access(v_id_person integer, v_id_location integer, v_code_permission text) RETURNS boolean
    LANGUAGE plpgsql
    AS $$

DECLARE ---- Данная функция показывает наличие разрешения на указанную складскую операцию ----

 vi_active     integer    := cn.status_active();
 x_access      BOOLEAN    := ro.is_w_chief(v_id_person) OR ro.is_deputy(v_id_person);
 vi_permission INTEGER    := (SELECT id_object FROM xc.c_permission WHERE f_code = v_code_permission);

BEGIN

 IF x_access THEN ---- У данного пользователя уже есть необходимые привилегии которые получены с помощью ролей. Таблица xm.k_permissions_wms здесь не пригодится ----
   RETURN x_access;
 END IF;

 ---- TODO: Подумать насчёт прав ИНСПЕКТОРА СКЛАДА  ----
 
 IF v_code_permission = cx.ro_wms_browse() THEN ----  Если нужно проверить есть ли право на выборку данных то есть специальная функция ----
   x_access := EXISTS (select * from xm.f_locations_to_browse(v_id_person) WHERE v_id_location = id_location_allowed );
   RETURN  x_access;
 END IF;
 
 x_access := EXISTS
 (
   SELECT main_list.* FROM ---- Находим разрешающие привилегии с учётом иерархии складов и привилегий ----
     (
       SELECT a1.*, a2.line_parent AS line_location, a2.id_object AS id_location_check, a3.id_object AS id_permission_check
       FROM
         ( SELECT * FROM xm.v_permissions_wms WHERE id_person = v_id_person ) a1
           INNER JOIN xc.v_location_s2    a2    ON xm.f_line_parent(a1.id_location,   a2.line_parent)
           INNER JOIN xc.v_permission_s2  a3    ON xm.f_line_parent(a1.id_permission, a3.line_parent)
     ) main_list

       LEFT JOIN ---- Находим запрещающие привилегии БЕЗ учёта иерархии складов и привилегий (запрещения раздаются в явном виде)  ----
       (
         select * FROM xm.k_permissions_wms WHERE id_person = v_id_person AND id_status != vi_active
       ) locked_permissions
       ON
         locked_permissions.id_location   = main_list.id_location_check
           AND
         locked_permissions.id_permission = main_list.id_permission_check

   WHERE
     main_list.id_location > 0
     AND
     locked_permissions.id_location IS NULL 
     AND 
     main_list.id_location   = v_id_location
     AND 
     main_list.id_permission = vi_permission
 );

 RETURN x_access;

END;
$$;