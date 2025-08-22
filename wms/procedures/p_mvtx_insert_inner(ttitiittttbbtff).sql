CREATE PROCEDURE wms.p_mvtx_insert_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN vi_mov bigint, IN vi_item bigint, IN vx_array_items text, IN vb_together_only boolean, IN vb_move_immediately boolean)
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
 x_proc        TEXT         := 'wms.p_mvtx_insert_inner';  b_access  BOOLEAN  := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 x_id_request  TEXT;

 x_min         INT4;
 x_max         INT4;

 x_count1      INT4 := 0; ---- Количество предметов указанное пользователем.
 x_count2      INT4 := 0; ---- Количество предметов, оставшееся после удаления уже имеющихся в списке на перемещение.
 x_count3      INT4 := 0; ---- Количество предметов, которое было записано на перемещение.
 x_count4      INT4 := 0; ---- Количество предметов, которое перемещено на другое место.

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

  call wms.p_mvtx_insert_inner ---- Ну а теперь - рекурсивный (но не зацикливающийся) вызов той же процедуры ----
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
    
      vi_mov              := vi_mov,
      vi_item             := 0,
      vx_array_items      := vx_array_items,
      vb_together_only    := false,
      vb_move_immediately := vb_move_immediately
  );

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
  id_row     INT4 NOT NULL GENERATED ALWAYS AS IDENTITY,
  id_item    BIGINT NOT NULL PRIMARY KEY,
  id_request TEXT NOT NULL,
  num_row    INT4 NOT NULL
) ON COMMIT DROP;

DELETE FROM temp_array_items WHERE id_request = x_id_request;


CREATE TEMPORARY TABLE IF NOT EXISTS temp_added_items
(
  id_item    BIGINT NOT NULL PRIMARY KEY,
  id_request TEXT NOT NULL
) ON COMMIT DROP;

DELETE FROM temp_added_items WHERE id_request = x_id_request;



INSERT INTO temp_array_items (id_item, id_request, num_row)
SELECT x.id_item_as_text::BIGINT, x.id_request, ROW_NUMBER () OVER ( ORDER BY x.id_item_as_text::BIGINT, x.id_request )
FROM
  (
    SELECT DISTINCT UNNEST(string_to_array(vx_array_items,',')) as id_item_as_text, x_id_request as id_request
  ) x;

IF NOT EXISTS(select * from temp_array_items where id_request = x_id_request) THEN
  o_error  := 60018;
  x_msg    := 'There is not a single number in the list of identifiers';
  o_res    := xm.f_return_code(o_error, vi_mov, 0, x_msg, x_note, v_req, x_empty, x_com);
RETURN; END IF;

SELECT count(*) INTO x_count1 FROM temp_array_items where id_request = x_id_request;

----------------------------------------------------------------------------------------------------------------------------------------------

SELECT MIN(num_row), MAX(num_row) INTO x_min, x_max FROM temp_array_items WHERE id_request = x_id_request; ---- Узнаем min и max. Первый заход.

IF (x_min IS NULL) OR (x_max IS NULL) OR x_min > x_max THEN
  o_error  := 60018;
  x_msg    := 'There is not a single number in the list of identifiers';
  o_res    := xm.f_return_code(o_error, vi_mov, 0, x_msg, x_note, v_req, x_empty, x_com);
RETURN; END IF;


DELETE ---- Убрать те предметы, которые уже итак были записаны на указанное перемещение ----
FROM temp_array_items b
  USING (select * from wms.mvtx where id_mov = vi_mov) f
WHERE
  b.id_item    = f.id_item AND
  b.id_request = x_id_request;



IF NOT EXISTS(select * from temp_array_items where id_request = x_id_request) THEN
  o_error  := 60052;
  x_msg    := 'All of the items you specified have already been added to the list previously';
  o_res    := xm.f_return_code(o_error, vi_mov, 0, x_msg, x_note, v_req, x_empty, x_com);
RETURN; END IF;


SELECT count(*) INTO x_count2 FROM temp_array_items where id_request = x_id_request;


SELECT MIN(num_row), MAX(num_row) INTO x_min, x_max FROM temp_array_items WHERE id_request = x_id_request; ---- Узнаем min и max. Второй заход.

IF (x_min IS NULL) OR (x_max IS NULL) OR x_min > x_max THEN
  o_error  := 60018;
  x_msg    := 'There is not a single number in the list of identifiers';
  o_res    := xm.f_return_code(o_error, vi_mov, 0, x_msg, x_note, v_req, x_empty, x_com);
RETURN; END IF;




IF x_count1 = 1 THEN ---- Предмет только один ----

  vb_together_only := FALSE;

END IF;


---- Организуем цикл по всем предметам ----

FOR i in x_min..x_max LOOP

    SELECT id_item INTO vi_item FROM temp_array_items WHERE id_request = x_id_request AND num_row = i;

    IF vi_item IS NULL THEN CONTINUE; END IF;

    call wms.p_mvtx_insert_one_inner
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

        vi_mov              := vi_mov,
        vi_item             := vi_item,
        vx_inv              := x_empty,
        vx_rfid             := x_empty,
        vx_code             := x_empty,
        vx_bar              := x_empty,

        vb_move_immediately := vb_move_immediately,
        vb_throw_exc        := vb_together_only     ---- Если это значение = TRUE, то даже при одной ошибке процедура выбросит EXCEPTION и все действия будут аннулированы ----
    );


    IF o_error = 0 THEN ---- Предмет добавлен в список успешно (и возможно сразу же и перемещён) ----

      INSERT INTO temp_added_items (id_item, id_request) VALUES ( vi_item, x_id_request );

    ELSE     ---- Ошибка при попытке добавить предмет в список на перемещение ( и возможно сразу же и переместить его ) ----

      NULL;

    END IF;

  END LOOP;


SELECT count(*) INTO x_count3 FROM temp_added_items where id_request = x_id_request;

x_count4 := CASE WHEN vb_move_immediately THEN x_count3 ELSE 0 END;

-------------------------------------------------------------------------------------------------------------------------------------
/*
x_msg :=

    'The number of items requested to be added to the relocation list:'        || ' ' ||  x_count1::TEXT || x_new_line2 ||
    'The number of items after sifting through the items already on the list:' || ' ' ||  x_count2::TEXT || x_new_line2 ||
    'The number of items added to the list to relocate:'                       || ' ' ||  x_count3::TEXT || x_new_line2 ||
    'The number of items transferred to another location:'                     || ' ' ||  x_count4::TEXT;
*/


x_note := 'Failed to add all the items you specified to the list for relocation';

IF x_count2 = x_count3 AND x_count2 > 0 AND x_count4 = 0 THEN
  x_note := 'The items you specified have been added to the list for relocation';
END IF;

IF x_count3 = 0 THEN
  x_note := 'No items have been added to the list for relocation';
END IF;

IF x_count2 = x_count3 AND x_count2 > 0 AND x_count4 = x_count3 THEN
  x_note := 'The items you specified have been moved to a new location';
END IF;


IF x_count3 > 0 THEN

  ---- Запишем в x_com список id (через запятую) тех предметов, которые были записаны успешно ----
  select string_agg( id_item::TEXT, ',' ) into x_com from temp_added_items where id_request = x_id_request;
  x_com := COALESCE(x_com, x_empty);

END IF;



/*
  ---- Запишем в x_com список id (через запятую) тех предметов, которые были записаны успешно ----
  select string_agg( id_item::TEXT, ',' ) into x_com from temp_added_items where id_request = x_id_request;
  x_com := COALESCE(x_com, x_empty);
*/

/*
  ---- Получим список всех предметов данного перемещения ----
  x_com := wms.f_mvtx_select_by_id_mov(v_id_mov);
*/



DELETE FROM temp_array_items WHERE id_request = x_id_request;
DELETE FROM temp_added_items WHERE id_request = x_id_request;

CALL wms.p_mvt_calculate_inner ( vi_mov => vi_mov );

---- Запишем в x_pak изменившийся объект "Перемещение" ----
x_pak  := wms.js_mvt_by_id(i_lang, vi_mov);

o_res  := xm.f_return_code(0, 0, 0, x_msg, x_note, v_req, x_pak, x_com);

o_res  := xm.f_return_code_add (o_res, x_empty, 1, 1, 0, 'Data1', 'Int32', 'The number of items requested to be added to the relocation list',          (x_count1::TEXT), x_empty, x_empty);
o_res  := xm.f_return_code_add (o_res, x_empty, 2, 2, 0, 'Data2', 'Int32', 'The number of items that remain after sifting through client data',         (x_count2::TEXT), x_empty, x_empty);
o_res  := xm.f_return_code_add (o_res, x_empty, 3, 3, 0, 'Data3', 'Int32', 'The number of items added to the list to relocate',                         (x_count3::TEXT), x_empty, x_empty);
o_res  := xm.f_return_code_add (o_res, x_empty, 4, 4, 0, 'Data4', 'Int32', 'The number of items transferred to another location',                       (x_count4::TEXT), x_empty, x_empty);

o_res  := xm.f_return_code_add (o_res, x_pak,   10, 10, 0, wms.gc_mv_transfer());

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