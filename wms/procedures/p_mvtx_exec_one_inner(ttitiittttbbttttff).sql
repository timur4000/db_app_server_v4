CREATE PROCEDURE wms.p_mvtx_exec_one_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN vi_mov bigint, IN vi_item bigint, IN vx_inv text, IN vx_rfid text, IN vx_code text, IN vx_bar text, IN vb_cancel boolean, IN vb_throw_exc boolean)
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
 x_proc        TEXT         := 'wms.p_mvtx_exec_one_inner';  b_access  BOOLEAN  := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 x_id_location   INTEGER := 0; ---- Текущая локация предмета ----
 x_id_dest       INTEGER := 0; ---- Новая   локация предмета ----

 x_flag_action   INTEGER := 0;
 x_new_location  INTEGER := 0;

 x_date_mov      wms.mv_main.d_mov%TYPE;

 x_count1        BIGINT;
 x_count2        BIGINT;
 x_count3        BIGINT;

BEGIN

/* =================================================================================================================================================== */

---- Правило 1. Перемещать можно только те предметы, которые находятся в статусе "DRAFT"     (т.е. само действие не было совершено) ----
---- Правило 2. Отменять   можно только те предметы, которые находятся в статусе "COMPLETED" (т.е. само действие    было совершено) ----
---- Правило 3. Перемещать или отменять можно только те предметы, относятся ровно к одному ID_MOV ----
---- Правило 4. ID_MOV указанный пользователем и ID_MOV предметов для перемещения или отмены должны быть равны ----
---- Правило 5. ID_MOV указанный пользователем для каждого предмета должен быть последним в смысле хронологии событий ----

/*

   Для поддержания логической целостности данных и хронологического порядка, должно выполняться правило:

   При добавлении предмета на ПЕРЕМЕЩЕНИЕ или РАСХОДОВАНИЯ в рамках определённого значения id_mov
   (относящегося к ПЕРЕМЕЩЕНИЮ или РАСХОДОВАНИЮ), это самое ПЕРЕМЕЩЕНИЕ или РАСХОДОВАНИЕ должно быть
   по времени самым поздним, по отношению ко всем другим ПЕРЕМЕЩЕНИЯМ или РАСХОДОВАНИЯМ,
   в которых участвовал данный предмет.

 */


vx_bar   := fx.not_null(vx_bar);
vx_inv   := fx.not_null(vx_inv);
vx_rfid  := fx.not_null(vx_rfid);
vx_code  := fx.not_null(vx_code);

IF vi_item <= 0 AND vx_rfid != x_empty THEN
  SELECT id_item INTO vi_item FROM wms.v_item_real WHERE f_rfid = vx_rfid;
  vi_item := COALESCE(vi_item, 0);
END IF;

IF vi_item <= 0 AND vx_code != x_empty THEN
  SELECT id_item INTO vi_item FROM wms.v_item_real WHERE f_code = vx_code;
  vi_item := COALESCE(vi_item, 0);
END IF;

IF vi_item <= 0 AND vx_inv != x_empty THEN
  SELECT id_item INTO vi_item FROM wms.v_item_real WHERE f_inv_num = vx_inv;
  vi_item := COALESCE(vi_item, 0);
END IF;

IF vi_item <= 0 AND vx_bar != x_empty THEN
  SELECT id_item INTO vi_item FROM wms.v_item_real WHERE f_bar = vx_bar;
  vi_item := COALESCE(vi_item, 0);
END IF;


IF vi_item <= 0 THEN
  o_error  := 60041;
  x_msg    := 'Could not find the item using the information you provided';
  o_res  := xm.f_return_code(o_error, vi_mov, 0, x_msg, x_note, v_req, x_empty, x_com);
  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;



IF NOT EXISTS(select * from wms.mvtx where id_mov = vi_mov and id_item = vi_item)  THEN
  o_error  := 60019;
  x_msg    := 'The item you specified does not exist in the specified relocation list';
  o_res  := xm.f_return_code(o_error, vi_mov, 0, x_msg, x_note, v_req, x_empty, x_com);
  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;


IF vb_cancel AND EXISTS(select * from wms.mvtx where id_mov = vi_mov and id_item = vi_item and flag_action = 0) THEN
  ---- Пользователь заказал отмену перемещения но предмет итак не является перемещённым ----
  o_error  := 0;
  x_msg    := 'There is no need to cancel the relocation, this item has not been relocated yet';
  x_note   := 'No action is required for this item';
  x_com    := 'No action was taken';
  o_res  := xm.f_return_code(o_error, vi_mov, 0, x_msg, x_note, v_req, x_empty, x_com);
RETURN; END IF;


IF vb_cancel = FALSE AND EXISTS(select * from wms.mvtx where id_mov = vi_mov and id_item = vi_item and flag_action > 0) THEN
  ---- Пользователь заказал перемещение но предмет итак уже является перемещённым ----
  o_error  := 0;
  x_msg    := 'Relocating the item you specified has already been done before';
  x_note   := 'No action is required for this item';
  x_com    := 'No action was taken';
  o_res  := xm.f_return_code(o_error, vi_mov, 0, x_msg, x_note, v_req, x_empty, x_com);
RETURN; END IF;


SELECT id_location,   d_mov  INTO x_id_location, x_date_mov  FROM wms.mv_main  WHERE id_mov = vi_mov;

IF x_id_location IS NULL THEN
  o_error  := 60041;
  x_msg    := 'Incorrect ID of a transfer object';
  x_note   := 'ID = ' || vi_mov::TEXT;
  o_res  := xm.f_return_code(o_error, vi_mov, 0, x_msg, x_note, v_req, x_empty, x_com);
  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;

select id_dest into x_id_dest FROM wms.mvt where id_mov = vi_mov;

IF ( x_id_dest IS NULL ) THEN
  o_error  := 60041;
  x_msg    := 'Incorrect ID of a transfer object';
  x_note   := 'ID = ' || vi_mov::TEXT;
  o_res  := xm.f_return_code(o_error, vi_mov, 0, x_msg, x_note, v_req, x_empty, x_com);
  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;

IF NOT EXISTS( SELECT * FROM xc.c_location WHERE id_object > 0 AND id_object = x_id_location ) THEN
  o_error  := 60019;
  x_msg    := 'No warehouse found';
  x_note   := 'ID = ' || x_id_location::TEXT;
  o_res  := xm.f_return_code(o_error, vi_mov, 0, x_msg, x_note, v_req, x_empty, x_com);
  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;

IF vb_cancel and NOT EXISTS( SELECT * FROM wms.v_item_real WHERE id_item = vi_item AND id_location = x_id_dest ) THEN
  o_error  := 60019;
  x_msg    := 'The item is not found at the location you specified';
  x_note   := 'Failed to cancel a relocation of the item';
  o_res  := xm.f_return_code(o_error, vi_mov, 0, x_msg, x_note, v_req, x_empty, x_com);
  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;

IF vb_cancel = FALSE and NOT EXISTS( SELECT * FROM wms.v_item_real WHERE id_item = vi_item AND id_location = x_id_location ) THEN
  o_error  := 60019;
  x_msg    := 'The item is not found at the location you specified';
  x_note   := 'Failed to transfer the item to a new location';
  o_res  := xm.f_return_code(o_error, vi_mov, 0, x_msg, x_note, v_req, x_empty, x_com);
  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;




IF vb_cancel THEN
  x_flag_action  := 0;
  x_new_location := x_id_location;
ELSE
  x_flag_action  := 1;
  x_new_location := x_id_dest;
END IF;



IF x_date_mov >= d_current THEN
  o_error  := 60052;
  x_msg    := 'The time you specified has not yet arrived';
  x_note   := 'ID = '   || vi_mov::TEXT;
  x_com    := 'The time specified in the Transfer object = ' || fx.date_to_string_minutes(x_date_mov);
  o_res  := xm.f_return_code(o_error, vi_mov, 0, x_msg, x_note, v_req, x_empty, x_com);
  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;


/* Действие с предметом (перемещение или отмена перемещения) возможно только если указанное действие ID_MOV для данного предмета является самым последним по времени */
IF wms.f_item_history_last_id_mov(vi_item) != vi_mov THEN
  o_error  := 60052;
  x_msg    := 'The "Transfer" object you specified is not the last action for this item';
  x_note   := 'The operation cannot be performed due to a violation of the chronology of events';
  x_com    := vi_item::TEXT;
  o_res  := xm.f_return_code(o_error, vi_mov, 0, x_msg, x_note, v_req, x_empty, x_com);
  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;



---- Следующие команды UPDATE как раз и производят операцию перемещения (или отмену перемещения) ----
UPDATE wms.w_item
SET id_location = x_new_location, flag_action = x_flag_action
WHERE
  id_item = vi_item
  AND
  flag_action != x_flag_action
  AND
  qty_current > 0
  AND
  id_location = CASE WHEN vb_cancel THEN x_id_dest ELSE x_id_location END;
GET DIAGNOSTICS x_count1 = ROW_COUNT;

UPDATE wms.mvtx
SET flag_action = x_flag_action
WHERE
  id_item = vi_item AND id_mov = vi_mov AND flag_action != x_flag_action;
GET DIAGNOSTICS x_count2 = ROW_COUNT;

UPDATE wms.h_item
SET flag_action = x_flag_action
WHERE
  id_item = vi_item AND id_mov = vi_mov AND id_type = wms.f_mv_type_transfer() AND flag_action != x_flag_action;
GET DIAGNOSTICS x_count3 = ROW_COUNT;

IF x_count1 != 1 OR x_count2 != 1 OR x_count3 != 1 THEN
  o_error  := 60015;
  x_msg    := 'An error occurred while trying to perform the action';
  x_note   := 'Item ID = ' || vi_item::TEXT;
  x_com    := 'c1=' || x_count1::TEXT || '; c2=' || x_count2::TEXT || '; c3=' || x_count3::TEXT || ';';
  o_res  := xm.f_return_code(o_error, vi_mov, 0, x_msg, x_note, v_req, x_empty, x_com);
  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;


/* ПОВТОРНАЯ ПРОВЕРКА. Действие с предметом (перемещение или отмена перемещения) возможно только если предмет относится к самому последнему (по времени) для этого предмета "Перемещению" */
IF wms.f_item_history_last_id_mov(vi_item) != vi_mov THEN
  o_error  := 60052;
  x_msg    := 'The "Transfer" object you specified is not the last action for this item';
  x_note   := 'The operation cannot be performed due to a violation of the chronology of events';
  x_com    := vi_item::TEXT;
  o_res  := xm.f_return_code(o_error, vi_mov, 0, x_msg, x_note, v_req, x_empty, x_com);
  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;

o_error  := 0;
x_note   := vi_mov::TEXT;
x_msg    := vi_item::TEXT;

o_res  := xm.f_return_code(o_error, x_flag_action, 0, x_msg, x_note, v_req, x_empty, x_com);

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


 IF xm.f_return_code_error(o_res, true) = FALSE THEN ---- Если в o_res ошибки нет, то сформируем значение o_res с кодом ошибки ----
   o_res := xm.f_return_code(o_error, i_invoker, x_id_event, x_msg, x_note, v_req, x_pak, x_com);
 END IF;

END;
$$;