CREATE PROCEDURE wms.p_mvax_insert_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN vi_mov bigint, IN vi_nomen integer, IN vx_inv text, IN vx_code text, IN vx_cell text, IN vx_rfid text, IN vx_bar text, IN vx_name text, IN vx_note text, IN vb_accept_immediately boolean, IN vi_record_number integer, IN vn_price numeric, IN vn_qty numeric)
    LANGUAGE plpgsql
    AS $$
DECLARE ---- Добавить в БД один или несколько новых предметов указанного типа (номенклатуры). Есть опция "принять на склад сразу" ----

 x_msg	       TEXT := '';
 x_pak 		     TEXT := '';
 x_exc		     TEXT := '';
 x_com         TEXT := '';
 x_note		     TEXT := '';
 x_table	     TEXT := '';
 x_state       TEXT := '';
 x_empty       TEXT := '';

 x_id_event    BIGINT       := 0;
 x_proc        TEXT         := 'wms.p_mvax_insert_inner';  b_access  BOOLEAN  := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 x_id_currency     INTEGER := xn.int4_wms_default_currency();

 x_id_location     INTEGER := 0;
 x_flag_arrival    INTEGER := 0;
 x_id_asset        INTEGER := 0;
 x_sep_int         INTEGER := 0;
 x_sep_real        INTEGER := 0;
 x_iterator        INTEGER := 0;

 x_id_item         BIGINT  := 0;

 x_count1          INTEGER := 0; ---- Количество созданных предметов         ----
 x_count2          INTEGER := 0; ---- Количество принятых на склад предметов ----
  
 x_inv_num         TEXT    := ''::TEXT;
 x_inv_num_part    TEXT    := fx.day_code();
 x_date_arrival    TIMESTAMP(0);

 vi_reg BIGINT; vi_entity INTEGER := 0; vx_entity TEXT := cx.entity_wms_item(); b_flag BOOLEAN;

BEGIN

/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

b_access :=

  ro.is_w_chief            (i_invoker)  OR
  ro.is_w_manager          (i_invoker)  OR
  ro.is_w_operator         (i_invoker)  OR
  ro.is_w_inspector        (i_invoker)  OR
  ro.is_admin_or_deputy    (i_invoker)  ;


IF b_access = false THEN
  o_error := 60009; x_msg := 'You do not have permission to perform this action';
  o_res   := xm.f_return_code(o_error, vi_mov, 0,x_msg, x_note, v_req);
RETURN; END IF;



SELECT id_location  INTO x_id_location   FROM wms.mv_main   WHERE id_mov = vi_mov;

IF x_id_location IS NULL THEN
  o_error  := 60019;
  x_msg    := 'No entry document found';
  x_note   := 'ID = ' || vi_mov::TEXT;
  o_res   := xm.f_return_code(o_error, vi_mov, 0,x_msg, x_note, v_req);
RETURN; END IF;

IF NOT EXISTS( SELECT * FROM xc.c_location WHERE id_object > 0 AND id_object = x_id_location ) THEN
  o_error  := 60019;
  x_msg    := 'No warehouse found';
  x_note   := 'ID = ' || x_id_location::TEXT;
  o_res   := xm.f_return_code(o_error, vi_mov, 0,x_msg, x_note, v_req);
RETURN; END IF;



SELECT id_asset INTO x_id_asset FROM wms.w_nomen WHERE id_nomen = vi_nomen;

IF x_id_asset IS NULL THEN
  o_error  := 60019;
  x_msg    := 'Incorrect nomenclature ID';
  x_note   := 'ID = ' || vi_nomen::TEXT;
  o_res   := xm.f_return_code(o_error, vi_mov, 0,x_msg, x_note, v_req);
RETURN; END IF;

IF x_id_asset = xn.int4_wms_asset_separable_int() THEN
  x_sep_int := 1;
END IF;

IF x_id_asset = xn.int4_wms_asset_separable_real() THEN
  x_sep_real := 1;
END IF;

IF x_sep_int = 0 AND x_sep_real = 0 AND vn_qty != 1 THEN
  o_error  := 60041;
  x_msg    := 'For an item of this type, the quantity must be equal to one';
  x_note   := wms.f_get_nomen_name( i_lang,vi_nomen);
  o_res   := xm.f_return_code(o_error, vi_mov, 0,x_msg, x_note, v_req);
RETURN; END IF;

IF vn_qty <= 0 THEN
  o_error  := 60041;
  x_com    := 'The quantity must be a positive number';
  x_note   := wms.f_get_nomen_name( i_lang,vi_nomen);
  x_msg    := 'The quantity you specified is not a positive number';
  o_res    := xm.f_return_code(o_error, vi_mov, 0,x_msg, x_note, v_req);
RETURN; END IF;

IF x_sep_int !=0 AND vn_qty != ROUND(vn_qty) THEN
  o_error  := 60041;
  x_msg    := 'For an item of this type, the quantity must be an integer number';
  x_note   := wms.f_get_nomen_name( i_lang,vi_nomen);
  o_res    := xm.f_return_code(o_error, vi_mov, 0,x_msg, x_note, v_req);
RETURN; END IF;

IF x_sep_int != 0 AND x_sep_real != 0 THEN ---- По идее в этот блок программа попасть никак не должна - это была бы внутренняя ошибка логики ----
  o_error  := 60041;
  x_com    := 'Error! x_sep_int != 0 and x_sep_real != 0';
  x_msg    := 'An inherent error of logic! Incorrect value of Asset ID or settings related to asset type';
  x_note   := wms.f_get_nomen_name( i_lang,vi_nomen);
  o_res    := xm.f_return_code(o_error, vi_mov, 0,x_msg, x_note, v_req);
RETURN; END IF;




vx_rfid := fx.not_null(vx_rfid);
vx_name := fx.not_null(vx_name);
vx_note := fx.not_null(vx_note);

vx_bar  := fx.not_null(vx_bar);
vx_inv  := fx.not_null(vx_inv);
vx_code := fx.not_null(vx_code);
vx_cell := fx.not_null(vx_cell);


IF vi_record_number > 1 THEN ---- Если записей несколько, то уникальные коды необходимо сбросить ----

  vx_bar  := x_empty;
  vx_inv  := x_empty;
  vx_code := x_empty;
  vx_rfid := x_empty;

END IF;






vi_entity := xm.f_get_id_entity(vx_entity, true);

SELECT d_mov INTO x_date_arrival FROM wms.mv_main WHERE id_mov = vi_mov;

FOR x_iterator IN 1..vi_record_number LOOP

    IF (vx_code = x_empty) THEN

      vx_code    := (wms.f_item_id_max() + 1)::TEXT || '-' || x_inv_num_part;
      IF EXISTS( select * from wms.w_item WHERE f_code = vx_code ) THEN
        vx_code  := vx_code || '-' || fx.random_code(8);
      END IF;

    END IF;


    IF (vx_inv = x_empty) THEN

      vx_inv  := vx_code;

      IF EXISTS( select * from wms.w_item WHERE f_inv_num = vx_inv ) THEN
        vx_inv := (wms.f_item_id_max() + 1)::TEXT || '-' || x_inv_num_part || '-' || fx.random_code(8);
      END IF;

    END IF;


    vi_reg := xm.f_create_new_id_reg(vi_entity, vx_entity, true);

    INSERT INTO wms.w_item

    (
      id_reg,
      id_nomen,
      id_currency,
      id_location,

      id_mov,
      id_mov_last,

      flag_arrival,
      flag_action,

      d_create,
      d_item,

      sep_real,
      sep_int,

      unit_price,

      qty_start,
      qty_current,


      f_inv_num,
      f_code,
      f_cell,
      f_rfid,
      f_bar
    )

    VALUES

      (
        vi_reg,
        vi_nomen,
        x_id_currency,
        x_id_location,

        vi_mov,
        vi_mov,

        x_flag_arrival,
        1,

        x_date_arrival,
        x_date_arrival,

        x_sep_real,
        x_sep_int,

        vn_price,
        vn_qty,

        CASE WHEN x_flag_arrival > 0 THEN vn_qty ELSE 0 END,

        vx_inv,
        vx_code,
        vx_cell,
        vx_rfid,
        vx_bar

      ) RETURNING id_item, f_inv_num INTO x_id_item, x_inv_num;


    b_flag := xm.f_register_id_object_after_creating(vi_reg, vi_entity, vx_entity, x_id_item, true);

    INSERT INTO wms.w_item_txt (id_item, id_lang, f_name, f_note) VALUES (x_id_item, i_lang, vx_name, vx_note);

    /***********************************************************************************************************************/
    IF vb_accept_immediately THEN ---- Пользователь желает сразу после создания предмета приняте его на склад ----
      
      call wms.p_mvax_accept_inner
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
        
          v_accept       := true,
          vi_item        := x_id_item,
          vx_array_items := x_empty
      );

      x_count2 := x_count2 + (CASE WHEN o_error = 0 THEN 1 ELSE 0 END);

    END IF;
    /***********************************************************************************************************************/

    x_count1 := x_count1 + 1;

    vx_code := x_empty;

    vx_inv  := x_empty;

  END LOOP;




IF x_count1 = vi_record_number THEN
  x_msg := x_count1::TEXT;
ELSE
  x_msg := x_count1::TEXT || ' / ' || vi_record_number::TEXT;
END IF;


IF (x_count1 > 0) THEN
  SELECT "NameNomen" || ' (' || "NameMeasure" || ') ' || "Article" INTO x_note FROM wms.rs_nomen_v1(i_lang, vi_nomen);
END IF;


---- DELETE FROM temp_new_items;

---- Теперь вычисляем изменения в объекте "Движение ---> Поступление" ----
CALL wms.p_mva_calculate_inner (  vi_mov => vi_mov );

IF x_count1 = 1 THEN ---- Если создан только один предмет, тогда в x_com запишем его инвентарный номер ----
  x_com := x_inv_num;
ELSE
  x_com := x_empty;
END IF;






o_list  := wms.js_mva_by_id(i_lang, vi_mov); ---- Выбираем один объект "Поступление" ----

o_res   := xm.f_return_code(0, 0, 0, x_msg, x_note, v_req, x_empty, x_com);

o_res   := xm.f_return_code_add(o_res, o_list, 3, 3, 0, wms.gc_mv_arrival());

x_msg   := x_count1::TEXT;
o_res   := xm.f_return_code_add
    (
    o_res, cx.empty_json_collection(), 1, 1, o_error,
    'Count of items',
    'Integer number as text',
    'The number of items that have been created in the database',
    x_msg,
    x_note,
    x_empty
    );

x_msg   := x_count2::TEXT;
o_res   := xm.f_return_code_add
(
    o_res, cx.empty_json_collection(), 2, 2, o_error,
    'Count of items',
    'Integer number as text',
    'The number of items that have been created and arrived to the warehouse',
    x_msg,
    x_note,
    x_empty
);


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