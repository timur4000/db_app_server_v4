CREATE PROCEDURE wms.p_mvcx_exec_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN vi_mov bigint, IN vi_item bigint, IN vx_array_items text, IN vb_together_only boolean, IN vb_cancel boolean)
    LANGUAGE plpgsql
    AS $$
DECLARE

 x_msg	       TEXT := '';
 x_pak 		     TEXT := '';
 x_exc		     TEXT := '';
 x_com         TEXT := '';
 x_note		     TEXT := '';
 x_table	     TEXT := '';
 x_state       TEXT := '';
 x_empty       TEXT := '';

 x_id_event    BIGINT       := 0;
 x_proc        TEXT         := 'wms.p_mvcx_exec_inner';  b_access  BOOLEAN  := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 x_id_request    TEXT;

 x_min    INT4;
 x_max    INT4;

 x_count1 INT4 := 0; ---- Количество предметов  указанное пользователем.
 x_count2 INT4 := 0; ---- Количество предметов, оставшееся после удаления тех, кто не входил в список.
 x_count3 INT4 := 0; ---- Количество предметов, которое было успешно обработано.

BEGIN

/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access, x_id_request); IF b_access = false THEN RETURN; END IF;

b_access :=

  ro.is_w_chief              (i_invoker)  OR
  ro.is_w_manager            (i_invoker)  OR
  ro.is_w_operator           (i_invoker)  OR
  ro.is_w_inspector          (i_invoker)  OR
  ro.is_admin_or_deputy      (i_invoker)  ;

IF b_access = false THEN
  o_error := 60009; x_msg := 'You do not have permission to perform this action';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;






IF vi_item > 0 THEN ------- Режим работы "Обработка только одного предмета" --------

  vx_array_items := vi_item::TEXT;

  call wms.p_mvcx_exec_inner  ---- Ну а теперь - рекурсивный (но не зацикливающийся) вызов той же процедуры ----
  (
      o_list         := x_pak,
      o_res          := o_res,
      o_error        := o_error,
      v_info         := v_info,
      i_invoker      := i_invoker,
      i_lang         := i_lang,
      v_lang         := v_lang,
      v_key          := v_key,
      v_req          := v_req,
      v_code         := v_code,

      vi_mov           := vi_mov,
      vi_item          := 0,
      vx_array_items   := vx_array_items,
      vb_together_only := true,
      vb_cancel        := vb_cancel
  );

RETURN; END IF;










IF NOT EXISTS(select * from wms.mvc WHERE id_mov = vi_mov) THEN
  o_error  := 60019;
  x_msg    := 'The "Consumption" object you specified was not found';
  o_res    := xm.f_return_code(o_error, vi_mov, 0, x_msg, x_note, v_req, x_empty, x_com);
RETURN; END IF;


IF
  NOT EXISTS(select * from wms.mvcx   WHERE id_mov = vi_mov)
    OR
  NOT EXISTS(select * from wms.h_item WHERE id_mov = vi_mov)
THEN
  o_error  := 60052;
  x_msg    := 'The "Consumption" object you specified does not contain items';
  o_res    := xm.f_return_code(o_error, vi_mov, 0, x_msg, x_note, v_req, x_empty, x_com);
RETURN; END IF;


vx_array_items := REPLACE( COALESCE(vx_array_items, x_empty), ' ', x_empty);

IF vx_array_items = x_empty THEN
  o_error  := 60041;
  x_msg    := 'You did not select any items';
  o_res    := xm.f_return_code(o_error, vi_mov, 0, x_msg, x_note, v_req, x_empty, x_com);
RETURN; END IF;

vx_array_items := TRIM(BOTH ',' FROM vx_array_items);


IF fb.comma_separated_integers(vx_array_items, false) = false THEN
  o_error  := 60041;
  x_msg    := 'The list of object identifiers is specified incorrectly';
  x_note   := 'Example of a list of identifiers: "125,346,789,22,405786,177,95112"';
  x_com    := 'The list must consist of positive integers separated by commas';
  o_res    := xm.f_return_code(o_error, vi_mov, 0, x_msg, x_note, v_req, x_empty, x_com);
RETURN; END IF;


CREATE TEMPORARY TABLE IF NOT EXISTS temp_array_items
(
  id_row        INT4   NOT NULL GENERATED ALWAYS AS IDENTITY,
  id_item       BIGINT NOT NULL PRIMARY KEY,
  id_request    TEXT   NOT NULL,
  flag_action   INT4       NULL,
  num_row       INT4   NOT NULL
)
ON COMMIT DROP;

DELETE FROM temp_array_items WHERE id_request = x_id_request;


CREATE TEMPORARY TABLE IF NOT EXISTS temp_processed_items
(
  id_item    BIGINT NOT NULL PRIMARY KEY,
  id_request TEXT   NOT NULL
)
ON COMMIT DROP;

DELETE FROM temp_processed_items WHERE id_request = x_id_request;



INSERT INTO temp_array_items (id_item, id_request, num_row)
SELECT x.id_item_as_text::BIGINT, x.id_request, ROW_NUMBER () OVER ( ORDER BY x.id_item_as_text::BIGINT, x.id_request )
FROM
(
  SELECT DISTINCT UNNEST(string_to_array(vx_array_items,',')) as id_item_as_text, x_id_request as id_request
) x
  INNER JOIN (select * from wms.mvcx where id_mov = vi_mov) f ON x.id_item_as_text::BIGINT = f.id_item;

SELECT count(*) INTO x_count1 FROM temp_array_items where id_request = x_id_request;


IF x_count1  = 0 THEN
  o_error  := 60018;
  x_msg    := 'There is not a single number in the list of identifiers';
  o_res    := xm.f_return_code(o_error, vi_mov, 0, x_msg, x_note, v_req, x_empty, x_com);
RETURN; END IF;

----------------------------------------------------------------------------------------------------------------------------------------------

SELECT MIN(num_row), MAX(num_row) INTO x_min, x_max FROM temp_array_items WHERE id_request = x_id_request; ---- Узнаем min и max. Первый заход.

IF (x_min IS NULL) OR (x_max IS NULL) OR x_min > x_max THEN
  o_error  := 60018;
  x_msg    := 'There is not a single number in the list of identifiers';
  o_res    := xm.f_return_code(o_error, vi_mov, 0, x_msg, x_note, v_req, x_empty, x_com);
RETURN; END IF;

SELECT COUNT(*) INTO x_count3
FROM temp_array_items x1
       INNER JOIN (select * from wms.mvcx where id_mov = vi_mov) x2
                  ON x1.id_item = x2.id_item
WHERE id_request = x_id_request;

IF x_count3 = 0 THEN
  o_error  := 60052;
  x_msg    := 'The items you specified do not match the "Consumption" object you specified';
  o_res    := xm.f_return_code(o_error, vi_mov, 0, x_msg, x_note, v_req, x_empty, x_com);
RETURN; END IF;


IF x_count3 != x_count1  THEN
  o_error  := 60052;
  x_msg    := 'Some of the items you specified do not match the "Consumption" object you specified';
  o_res    := xm.f_return_code(o_error, vi_mov, 0, x_msg, x_note, v_req, x_empty, x_com);
RETURN; END IF;

x_count3 := 0;

---- Установить значение flag_action для всех строк из временной таблицы ----
UPDATE temp_array_items

SET flag_action = x2.flag_action

FROM (SELECT * FROM wms.mvcx where id_mov = vi_mov) x2

WHERE temp_array_items.id_item = x2.id_item AND temp_array_items.id_request = x_id_request;


---- Убрать те предметы, которые не содержатся в списке на указанное перемещение ----
DELETE FROM temp_array_items WHERE id_request = x_id_request AND flag_action IS NULL;



/*
 x_msg    := v_json; --json_agg  (x) from (select * from temp_array_items) x;
 v_rc     := xm.f_return_code(60018, 0, x_msg, x_note, v_json, x_pak, x_com);
 RETURN;
*/

IF NOT EXISTS(select * from temp_array_items where id_request = x_id_request) THEN
  o_error  := 60052;
  x_msg    := 'All of the items you specified are not on the consumption list';
  o_res    := xm.f_return_code(o_error, vi_mov, 0, x_msg, x_note, v_req, x_empty, x_com);
RETURN; END IF;



IF vb_cancel AND NOT EXISTS(select * from temp_array_items where flag_action != 0 and id_request = x_id_request) THEN
  o_error  := 60052;
  x_msg    := 'All of the items you specified have not been consumed. You do not need to cancel the consumption of items';
  x_note   := 'The operation you specified was not performed';
  o_res    := xm.f_return_code(o_error, vi_mov, 0, x_msg, x_note, v_req, x_empty, x_com);
RETURN; END IF;

IF vb_cancel = FALSE AND NOT EXISTS(select * from temp_array_items where flag_action = 0 and id_request = x_id_request) THEN
  x_msg    := 'All of the items you specified have already been consumed before. You do not need to perform the consumption of items again';
  x_note   := 'The operation you specified was not performed';
  o_res    := xm.f_return_code(o_error, vi_mov, 0, x_msg, x_note, v_req, x_empty, x_com);
RETURN; END IF;


DELETE FROM temp_array_items
where
  id_request = x_id_request
  AND
  ( ( flag_action = 0 and vb_cancel ) OR (flag_action != 0 and vb_cancel = false) );


SELECT count(*) INTO x_count2 FROM temp_array_items where id_request = x_id_request;

SELECT MIN(num_row), MAX(num_row) INTO x_min, x_max FROM temp_array_items WHERE id_request = x_id_request; ---- Узнаем min и max. Второй заход.

IF (x_count2 = 0) OR (x_min IS NULL) OR (x_max IS NULL) OR (x_min > x_max) THEN
  o_error  := 60018;
  x_msg    := 'There is not a single number in the list of identifiers';
  o_res    := xm.f_return_code(o_error, vi_mov, 0, x_msg, x_note, v_req, x_empty, x_com);
RETURN; END IF;


/*
IF x_count2 = 1 THEN ---- Предмет только один ----

  v_together_only := TRUE;

END IF;
*/

---- Организуем цикл по всем предметам ----

FOR i in x_min..x_max LOOP

    SELECT id_item INTO vi_item FROM temp_array_items WHERE id_request = x_id_request AND num_row = i;

    IF vi_item IS NULL THEN CONTINUE; END IF;


    call wms.p_mvcx_exec_one_inner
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

        vi_mov       := vi_mov,
        vi_item      := vi_item,
        vx_inv       := x_empty,
        vx_rfid      := x_empty,
        vx_code      := x_empty,

        vx_bar       := x_empty,
        vb_cancel    := vb_cancel,
        vb_throw_exc := vb_together_only ---- Если это значение = TRUE, то даже при одной ошибке процедура выбросит EXCEPTION и все действия будут аннулированы ----
    );



    IF o_error = 0 THEN ---- Действие над предметом выполнено успешно ----

      INSERT INTO temp_processed_items (id_item, id_request) VALUES ( vi_item, x_id_request );

    ELSE     ---- Ошибка при попытке провести перемещение (или отменить перемещение) ----

      NULL;

    END IF;

  END LOOP;


SELECT count(*) INTO x_count3 FROM temp_processed_items where id_request = x_id_request;

-------------------------------------------------------------------------------------------------------------------------------------


x_note := 'Failed to process all the items you specified';

IF x_count2 = x_count3 AND x_count2 > 0 THEN
  x_note := CASE WHEN vb_cancel THEN 'The consumption of the items you specified has been cancelled' ELSE 'The items you specified have been consumed' END;
END IF;

IF x_count3 = 0 THEN
  x_note := CASE WHEN vb_cancel THEN 'The consumption of the items you specified has not been cancelled' ELSE 'The items you specified have not been consumed' END;
END IF;


IF x_count3 > 0 THEN

  ---- Запишем в x_com список id (через запятую) тех предметов, которые были обработаны успешно ----
  select string_agg( id_item::TEXT, ',' ) into x_com from temp_processed_items where id_request = x_id_request;
  x_com := COALESCE(x_com, x_empty);

END IF;


DELETE FROM temp_array_items     WHERE id_request = x_id_request;
DELETE FROM temp_processed_items WHERE id_request = x_id_request;

CALL wms.p_mvc_calculate_inner(vi_mov => vi_mov);

---- Запишем в x_pak изменившийся объект "Расходование" ----
x_pak  := wms.js_mvc_by_id(i_lang, vi_mov);

/*

Клиенту нужно предоставить также следующие данные

 x_count1  ---- Количество предметов  указанное пользователем.
 x_count2  ---- Количество предметов, оставшееся после удаления тех, кто не входил в список.
 x_count3  ---- Количество предметов, которое было успешно обработано.

 TODO: Продумать, какую ещё инфу можно предоставить клиенту

 например список id item которые были обработаны успешно

*/

o_res  := xm.f_return_code(0, 0, 0, x_msg, x_note, v_req, x_empty, x_com);

o_res  := xm.f_return_code_add (o_res, x_empty, 1, 1, 0, 'Data1', 'Int32', 'The number of items that client sent to the application server',            (x_count1::TEXT), x_empty, x_empty);
o_res  := xm.f_return_code_add (o_res, x_empty, 2, 2, 0, 'Data2', 'Int32', 'The number of items that remain after sifting through client data',         (x_count2::TEXT), x_empty, x_empty);
o_res  := xm.f_return_code_add (o_res, x_empty, 3, 3, 0, 'Data3', 'Int32', 'The number of items that have been successfully processed in this process', (x_count3::TEXT), x_empty, x_empty);

o_res  := xm.f_return_code_add (o_res, x_pak,   10, 10, 0, wms.gc_mv_consumption());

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