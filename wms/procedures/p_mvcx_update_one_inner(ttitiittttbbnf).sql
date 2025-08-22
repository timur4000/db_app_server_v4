CREATE PROCEDURE wms.p_mvcx_update_one_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN vi_mov bigint, IN vi_item bigint, IN vn_qty_to_consume numeric, IN vb_throw_exc boolean)
    LANGUAGE plpgsql
    AS $$
DECLARE ---- Изменить количество на расходование для одного предмета ----

 x_msg	       TEXT := '';
 x_pak 		     TEXT := '';
 x_exc		     TEXT := '';
 x_com         TEXT := '';
 x_note		     TEXT := '';
 x_table	     TEXT := '';
 x_state       TEXT := '';
 x_empty       TEXT := '';

 x_id_event    BIGINT       := 0;
 x_proc        TEXT         := 'wms.p_mvcx_update_one_inner';  b_access  BOOLEAN  := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 x_id_location INTEGER := 0; ---- Текущая локация предмета ----

 x_flag_action INTEGER := 0;

 x_id_mov      BIGINT  := 0;
 x_id_item     BIGINT  := 0;

 x_sep_int     INTEGER := 0;
 x_sep_real    INTEGER := 0;

 x_item_time   TIMESTAMP(0);

 x_date_mov      wms.mv_main.d_mov%TYPE;
 x_qty_current   DECIMAL(19,4);

 x_rows_affected  BIGINT;

 x_group_mov      TEXT := wms.gc_mv_consumption();
 x_group_item     TEXT := wms.gc_main_item();

 xco_one_movement TEXT; ---- COLLECTION in JSON format (object type: Consumption)          ----
 xco_one_item     TEXT; ---- COLLECTION in JSON format (object type: Item for consumption) ----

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
  o_error := 60009; x_msg := 'You do not have permission to change a quantity of the item to consume';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;


call wms.p_mvcx_select_inner
(
    o_list      := xco_one_item,
  
    o_res       := o_res,
    o_error     := o_error,
    v_info      := v_info,
    i_invoker   := i_invoker,
    i_lang      := i_lang,
    v_lang      := v_lang,
    v_key       := v_key,
    v_req       := v_req,
    v_code      := v_code,

    vi_mov      := vi_mov,
    vi_item     := vi_item,
    vi_count    := 0,
    vi_limit    := 0,
    vi_offset   := 0
);


IF vn_qty_to_consume <= 0 THEN
  o_error  := 60041;
  x_msg    := 'The quantity to consume must be a positive number';
  x_note   := vn_qty_to_consume::TEXT;
  o_res  := xm.f_return_code(o_error, vi_item, 0, x_msg, x_note, v_req, x_pak, x_com);

  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;



SELECT id_location,   d_mov  INTO x_id_location, x_date_mov  FROM wms.mv_main  WHERE id_mov = vi_mov;

SELECT
  id_item,   sep_real,   sep_int,   id_mov_last, flag_action,   d_item,      qty_current
INTO
  x_id_item, x_sep_real, x_sep_int, x_id_mov,    x_flag_action, x_item_time, x_qty_current
FROM
  wms.v_item_real
WHERE id_item = vi_item AND id_location = x_id_location;

x_id_item := COALESCE (x_id_item, 0);

IF x_id_item <= 0 THEN
  o_error  := 60019;
  x_msg    := 'Could not find the item using the information you provided';
  o_res  := xm.f_return_code(o_error, vi_item, 0, x_msg, x_note, v_req, x_pak, x_com);

  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;


IF x_qty_current < vn_qty_to_consume THEN
  o_error  := 60041;
  x_msg    := 'The quantity you specified for consumption exceeds the quantity available';
  o_res  := xm.f_return_code(o_error, vi_item, 0, x_msg, x_note, v_req, x_pak, x_com);

  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;


IF vi_mov != x_id_mov OR vi_mov != wms.f_item_history_last_id_mov(vi_item) THEN
  o_error  := 60052;
  x_msg    := 'The "Consumption" object you specified is not the last one in the chronology for this item';
  o_res  := xm.f_return_code(o_error, vi_item, 0, x_msg, x_note, v_req, x_pak, x_com);

  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;


IF x_flag_action != 0 THEN
  o_error  := 60052;
  x_msg    := 'You cannot change the quantity consumed if the item has already been consumed';
  x_note   := 'To change the quantity to be consumed, you must first cancel the consuming operation';
  o_res  := xm.f_return_code(o_error, vi_item, 0, x_msg, x_note, v_req, x_pak, x_com);

  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;


IF NOT EXISTS( SELECT * FROM xc.c_location WHERE id_object > 0 AND id_object = x_id_location ) THEN
  o_error  := 60019;
  x_msg    := 'No warehouse found';
  x_note   := 'ID = ' || x_id_location::TEXT;
  o_res  := xm.f_return_code(o_error, vi_item, 0, x_msg, x_note, v_req, x_pak, x_com);

  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;


IF x_sep_real = 0 AND x_sep_int = 0 THEN
  o_error  := 60041;
  x_msg    := 'For an item of this type, the quantity to consume must always be equal to one';
  x_note   := 'For an item of this type, the quantity to consume cannot be changed';
  x_com    := 'There is no point in trying to make changes to the quantity if the quantity should always be equal to one for items of this type';
  o_res  := xm.f_return_code(o_error, vi_item, 0, x_msg, x_note, v_req, x_pak, x_com);

  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;


IF (x_sep_real = 0) AND (fb.decimal_is_integer(vn_qty_to_consume) = FALSE) THEN
  o_error  := 60041;
  x_msg    := 'For an item of this type, the quantity to consume must always be an integer number';
  o_res  := xm.f_return_code(o_error, vi_item, 0, x_msg, x_note, v_req, x_pak, x_com);

  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;


IF (fb.decimal_is_integer(vn_qty_to_consume * 10000) = FALSE) THEN
  o_error  := 60041;
  x_msg    := 'You cannot enter more than four decimal places in the fractional part of a number';
  o_res  := xm.f_return_code(o_error, vi_item, 0, x_msg, x_note, v_req, x_pak, x_com);

  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;

/*  ----------------------------------------------------------------------------------------------------------------  */

UPDATE
  wms.mvcx
SET
  qty_minus = vn_qty_to_consume,
  qty_after = qty_before - vn_qty_to_consume
WHERE
  id_mov = vi_mov
  AND
  id_item = vi_item
  AND
  flag_action = 0
  AND
  vn_qty_to_consume > 0
  AND
  qty_before >= vn_qty_to_consume;

GET DIAGNOSTICS x_rows_affected = ROW_COUNT;


IF x_rows_affected != 1 THEN

  o_error  := 60015;
  x_msg    := 'An error occurred when trying to change the consumable quantity of an item';
  x_note   := 'Item ID = ' || vi_item::TEXT;
  o_res  := xm.f_return_code(o_error, vi_item, 0, x_msg, x_note, v_req, x_pak, x_com);

  RAISE EXCEPTION '%', x_msg;

RETURN; END IF;


UPDATE
  wms.h_item
SET
  qty_item = vn_qty_to_consume
WHERE
  id_mov = vi_mov
  AND
  id_item = vi_item
  AND
  flag_action = 0
  AND
  id_type = wms.f_mv_type_consumption();

GET DIAGNOSTICS x_rows_affected = ROW_COUNT;

IF x_rows_affected != 1 THEN
  o_error  := 60015;
  x_msg    := 'An error occurred when trying to change the consumable quantity of an item';
  x_note   := 'Item ID = ' || vi_item::TEXT;
  o_res  := xm.f_return_code(o_error, vi_item, 0, x_msg, x_note, v_req, x_pak, x_com);

  RAISE EXCEPTION '%', x_msg;
RETURN; END IF;

/*  ----------------------------------------------------------------------------------------------------------------  */

CALL wms.p_mvc_calculate_inner(vi_mov => vi_mov);

xco_one_movement := wms.js_mvc_by_id(vi_mov);---- Запишем в xco_one_movement изменившийся объект "Расходование" ----

call wms.p_mvcx_select_inner
(
  o_list      := xco_one_item,

  o_res       := o_res,
  o_error     := o_error,
  v_info      := v_info,
  i_invoker   := i_invoker,
  i_lang      := i_lang,
  v_lang      := v_lang,
  v_key       := v_key,
  v_req       := v_req,
  v_code      := v_code,

  vi_mov      := vi_mov,
  vi_item     := vi_item,
  vi_count    := 0,
  vi_limit    := 0,
  vi_offset   := 0
);


x_note   := vi_mov::TEXT;
x_msg    := vi_item::TEXT;


o_res  := xm.f_return_code(0, vi_item, 0, x_msg, x_note, v_req, x_pak, x_com);

o_res  := xm.f_return_code_add ( o_res, xco_one_item,     1, 1, o_error, wms.gc_main_item() );

o_res  := xm.f_return_code_add ( o_res, xco_one_movement, 2, 2, o_error, wms.gc_mv_consumption() );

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
    o_res := xm.f_return_code(o_error, i_invoker, x_id_event, x_msg, x_note, v_req, x_empty, x_com);
  END IF;

END;
$$;