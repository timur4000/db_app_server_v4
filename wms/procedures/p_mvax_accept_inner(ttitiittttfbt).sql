CREATE PROCEDURE wms.p_mvax_accept_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN v_accept boolean, IN vi_item bigint, IN vx_array_items text)
    LANGUAGE plpgsql
    AS $$
DECLARE

  /*
  
      Данная процедура может как принять предмет (предметы) на склад,
      так и отменить приёмку предметов на склад (см. аргумент v_accept)
      
      Если v_accept = TRUE то это означает приёмку на склад, иначе - отмену приёмки.
      
      Процедура может работать в режиме "массив" (один или несколько предметов) и в режиме "ровно один предмет".
      
      Если аргумент v_id_item > 0 то процедура работает в режиме "ровно один предмет".
      Иначе - процедура работает в режиме "массив" (один или несколько предметов)
  
      
      Пример значения аргумента v_array_items:
      
      178,985,84727,215002,215003,450426
      
      т.е. это натуральные числа, разделённые запятой.
  
  */
  
  
 x_msg	       TEXT := '';
 x_pak 		     TEXT := '';
 x_exc		     TEXT := '';
 x_com         TEXT := '';
 x_note		     TEXT := '';
 x_table	     TEXT := '';
 x_state       TEXT := '';
 x_empty       TEXT := '';

 x_id_event    BIGINT       := 0;
 x_proc        TEXT         := 'wms.p_mvax_accept_inner';  b_access  BOOLEAN  := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 x_date            TIMESTAMP(0);
 x_qty             NUMERIC(19,4) := 0;

 x_flag_arrival    INTEGER := 0;
 x_count           INTEGER := 0;
 x_id_mov          BIGINT  := 0;
 x_id_item         BIGINT  := 0;

 x_group           TEXT; 
 x_id_request      TEXT    := i_invoker::TEXT || '-' || fx.random_code(10); ---- Unique code of this procedure call ----

BEGIN

/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

b_access :=

  ro.is_w_chief              (i_invoker)  OR
  ro.is_w_manager            (i_invoker)  OR
  ro.is_w_operator           (i_invoker)  OR
  ro.is_w_inspector          (i_invoker)  OR
  ro.is_admin_or_deputy      (i_invoker) ;


IF b_access = false THEN
  o_error := 60009; x_msg := 'You do not have permission to perform this action';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;




IF vi_item > 0 THEN ------- Режим работы "Обработка только одного предмета" --------

  vx_array_items := vi_item::TEXT;
  vi_item        := 0;

  call wms.p_mvax_accept_inner  ---- Ну а теперь - рекурсивный (но не зацикливающийся) вызов той же процедуры ----
  (
      o_list       := x_pak,
      o_res        := o_res,
      o_error      := o_error,
      v_info       := v_info,
      i_invoker    := i_invoker,
      i_lang       := i_lang,
      v_lang       := v_lang,
      v_key        := v_key,
      v_req        := v_req,
      v_code       := v_code,

      v_accept       := v_accept,
      vi_item        := 0,
      vx_array_items := vx_array_items
    );

RETURN; END IF;




vx_array_items := REPLACE(vx_array_items, ' ', '');

IF fb.comma_separated_integers(vx_array_items, false) = false THEN
  o_error  := 60041;
  x_msg    := 'The list of object identifiers is specified incorrectly';
  x_note   := 'Example of a list of identifiers: "125,346,789,22,405786,177,95112"';
  x_com    := 'The list must consist of positive integers separated by commas';
  o_res    := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;




CREATE TEMPORARY TABLE
IF NOT EXISTS temp_array_items
(
  id_row     INT4   NOT NULL GENERATED ALWAYS AS IDENTITY,
  id_item    BIGINT NOT NULL PRIMARY KEY,
  id_request TEXT   NOT NULL
)
ON COMMIT DROP;

DELETE FROM temp_array_items WHERE id_request = x_id_request;


INSERT INTO temp_array_items (id_item, id_request)
SELECT x.id_item_as_text::BIGINT, x.id_request
FROM
  (
    SELECT DISTINCT UNNEST(string_to_array(vx_array_items,',')) as id_item_as_text, x_id_request as id_request
  ) x;

IF NOT EXISTS(select * from temp_array_items where id_request = x_id_request) THEN
  o_error  := 60041;
  x_msg    := 'There is not a single number in the list of identifiers';
  o_res    := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;

IF v_accept THEN
  x_flag_arrival := 1;
END IF;

-------------------------------------------------------------------------------------------------------------------------------------
SELECT COUNT(*), MAX(id_mov) INTO x_count, x_id_mov FROM
  (
    SELECT DISTINCT a.id_mov FROM wms.w_item a
    INNER  JOIN temp_array_items b ON a.id_item = b.id_item
    WHERE  id_request = x_id_request
  ) query1;


IF x_count > 1 THEN ---- Допускается приём на склад предметов относящихся только к одному объекту "Поступление" (то же самое касается и отмены приёма) ----
  o_error  := 60041;
  x_msg    := 'You have selected items that apply to more than one "Arrival" object';
  x_note   := 'You should select the items that apply to only one "Arrival" object';
  o_res    := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;
-------------------------------------------------------------------------------------------------------------------------------------





IF v_accept = FALSE THEN ---- Отменить приём предметов на склад ----

  IF EXISTS (Select * From wms.mvtx t1 inner join temp_array_items t2 on t1.id_item = t2.id_item WHERE t2.id_request = x_id_request) THEN

    x_msg    := 'One or more of the items you specified were recorded in the "Transfer" object';
    x_note   := 'In order to cancel the acceptance of an item into the warehouse, it is necessary to cancel all actions with this item that occurred after acceptance into the warehouse';
    x_note   := 'To cancel the acceptance of an item, you must first cancel all subsequent actions on that item in reverse chronological order';

    SELECT MAX(t1.id_mov) INTO x_id_mov From wms.mvtx t1 inner join temp_array_items t2 on t1.id_item = t2.id_item where t2.id_request = x_id_request;

    Select MAX(t1.id_item) into x_id_item From wms.mvtx t1
    inner join temp_array_items t2 on t1.id_item = t2.id_item
    where t1.id_mov = x_id_mov and t2.id_request = x_id_request;

    ---- Здесь желательно в o_res вывести один объект "Перемещение" (id_mov = x_id_mov) ----
    ---- Если это сделать то пользователь поймет в каком объекте "Перемещение" находится данный предмет ----

    o_error  := 60052;
    o_list   := wms.js_mvt_by_id(i_lang,x_id_mov);
    x_com    := wms.gc_mv_transfer();
    o_res    := xm.f_return_code(o_error, x_id_item, 0, x_msg, x_note, v_req, x_pak, x_com);
    o_res    := xm.f_return_code_add(o_res, o_list, 1, 1, 0, x_com);

RETURN; END IF;



  IF EXISTS (Select * From wms.mvcx t1 inner join temp_array_items t2 on t1.id_item = t2.id_item WHERE t2.id_request = x_id_request) THEN

    x_msg    := 'One or more of the items you specified were recorded in the "Consumption" object';
    x_note   := 'In order to cancel the acceptance of an item into the warehouse, it is necessary to cancel all actions with this item that occurred after acceptance into the warehouse';
    x_note   := 'To cancel the acceptance of an item, you must first cancel all subsequent actions on that item in reverse chronological order';

    SELECT MAX(t1.id_mov) INTO x_id_mov From wms.mvcx t1 inner join temp_array_items t2 on t1.id_item = t2.id_item where t2.id_request = x_id_request;

    Select MAX(t1.id_item) into x_id_item From wms.mvcx t1
    inner join temp_array_items t2 on t1.id_item = t2.id_item
    where t1.id_mov = x_id_mov and t2.id_request = x_id_request;

    ---- Здесь желательно в o_res вывести один объект "Расходование" (id_mov = x_id_mov) ----
    ---- Если это сделать то пользователь поймет в каком объекте "Расходование" находится данный предмет ----

    o_error  := 60052;
    o_list   := wms.js_mvc_by_id(i_lang,x_id_mov);
    x_com    := wms.gc_mv_consumption();
    o_res    := xm.f_return_code(o_error, x_id_item, 0, x_msg, x_note, v_req, x_pak, x_com);
    o_res    := xm.f_return_code_add(o_res, o_list, 1, 1, 0, x_com);

    RETURN; END IF;

END IF;





SELECT d_mov   INTO x_date FROM wms.mv_main WHERE id_mov  = x_id_mov;

---- Очень интересная техника. Запрос на UPDATE заворачивается в CTE и здесь важно указать RETURNING ----
WITH updated_rows  AS
(
 UPDATE wms.w_item
   SET
     flag_arrival = x_flag_arrival, ---- Принять или отменить приём предметов на склад ----   
     flag_action  = 1,
     qty_current  = CASE WHEN v_accept THEN qty_start ELSE 0 END, ---- Количество предметов на складе ----
     d_item       = CASE WHEN v_accept THEN x_date    ELSE d_create END,
     id_mov_last  = CASE WHEN v_accept THEN x_id_mov  ELSE id_mov   END

   FROM      temp_array_items

   WHERE  wms.w_item.flag_arrival != x_flag_arrival
     AND  wms.w_item.id_item       = temp_array_items.id_item
     AND  temp_array_items.id_request = x_id_request
     AND  wms.w_item.id_mov = x_id_mov
   RETURNING wms.w_item.id_item ---- По каждому предмету будет получен свой id_item и в итоге весь набор этих id_item попадёт в CTE таблицу updated_rows ----
)

select ---- Получаем список id (через запятую) тех предметов, которые были обновлены в запросе на UPDATE (приняты на склад или наоборот отменён приём) ----

       string_agg( id_item::TEXT, ',' ), count(*) into x_com, x_count

from updated_rows;



---- Если предмет на склад не поступил то в таблице wms.h_item не должно быть строк, относящихся к данному предмету ----
DELETE  FROM   wms.h_item  USING temp_array_items WHERE wms.h_item.id_item = temp_array_items.id_item AND temp_array_items.id_request = x_id_request;

IF x_flag_arrival > 0 THEN
  DECLARE
    cursor1 CURSOR FOR  SELECT * FROM temp_array_items WHERE id_request = x_id_request ORDER BY id_item;
    record1 RECORD;
  BEGIN
    OPEN cursor1;
    LOOP
      
      FETCH cursor1 INTO record1; EXIT WHEN NOT FOUND;

      SELECT qty_start INTO x_qty  FROM wms.w_item  WHERE id_item = record1.id_item;

      INSERT INTO wms.h_item 
        ( id_mov, id_type, id_item, flag_action, d_mov, qty_item )
      VALUES   
        ( x_id_mov, wms.f_mv_type_arrival(), record1.id_item, x_flag_arrival, x_date, x_qty  );

    END LOOP;
    CLOSE cursor1;
  END;
END IF;




---- Теперь вычисляем изменения в объекте "Движение ---> Поступление" ----
CALL wms.p_mva_calculate_inner ( vi_mov => x_id_mov );


/* x_com содержит идентификаторы всех предметов, у которых значение flag_arrival изменилось  */

o_list   := wms.js_mva_by_id(i_lang,x_id_mov); ---- Выбираем один объект "Поступление" ----
o_res    := xm.f_return_code(0, 0, 0, x_msg, x_note, v_req, x_pak, x_com);
x_group  := wms.gc_mv_arrival(); 
o_res    := xm.f_return_code_add(o_res, o_list, 1, 1, 0, x_group);

DELETE FROM temp_array_items WHERE id_request = x_id_request;

/* =================================================================================================================================================== */

EXCEPTION  WHEN OTHERS THEN GET STACKED DIAGNOSTICS

 x_msg   = MESSAGE_TEXT, x_state = RETURNED_SQLSTATE, x_e1 = PG_EXCEPTION_HINT, x_e2 = PG_EXCEPTION_DETAIL,  x_e3 = PG_EXCEPTION_CONTEXT,  x_t1 = SCHEMA_NAME, x_t2 = TABLE_NAME, x_t3 = COLUMN_NAME, x_t4 = PG_DATATYPE_NAME, x_t5 = CONSTRAINT_NAME; 
 x_exc   = x_e3 || ' ' || TRIM( REPLACE ( x_e1 || '; ' || x_e2, '; ;', '') ); x_table = TRIM( REPLACE ( x_t1 || '; ' || x_t2 || '; ' || x_t3 || '; ' || x_t4 || '; ' || x_t5, '; ;', '') );
 o_error := xm.f_get_id_msg ( x_msg, 60015, true );

CALL xm.p_event
  (
  v_id_person    => i_invoker,
  v_id_lang      => 0,
  v_id_msg       => o_error,

  v_id_log_level => cn.log_level_error(),
  v_id_entity    => 0,
  v_id_object    => 0,
  v_id_reg       => 0,

  v_code_entity  => x_empty,
  v_code_object  => x_empty,
  v_code_lang    => x_empty,
  v_name_object  => x_empty,
  v_desc_object  => x_empty,
  v_prop_object  => x_empty,
  v_text_event   => x_msg,
  v_note_event   => x_empty,
  v_code_request => v_code,

  v_request      => v_req,
  v_module       => x_proc,

  v_state        => x_state,
  v_exc          => x_exc,
  v_table        => x_table,
  v_id_event     => x_id_event
  );

 o_res := xm.f_return_code(o_error, i_invoker, x_id_event, x_msg, x_note, v_req, x_pak, x_com);
 
END;
$$;