CREATE PROCEDURE wms.p_mvtx_delete(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
    LANGUAGE plpgsql
    AS $$
DECLARE ---- Удаление предметов из списка на ТРАНСФЕР ----

 x_msg	       TEXT := '';
 x_exc		     TEXT := '';
 x_pak         TEXT := '';
 x_com         TEXT := '';
 x_note		     TEXT := '';
 x_table	     TEXT := '';
 x_state       TEXT := '';
 x_empty       TEXT := '';
 x_id_event    BIGINT   := 0;
 x_proc        TEXT     := 'wms.p_mvtx_delete';   b_access BOOLEAN := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 x_code           TEXT;
 z_array          TEXT;

 z_id_object      BIGINT;
 z_id_mov         BIGINT;
 x_id_mov         BIGINT;

 x_min            BIGINT;
 x_max            BIGINT;

 x_count1         BIGINT;
 x_count2         BIGINT;
 x_rows_affected  BIGINT;

BEGIN
  
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access, x_code); IF b_access = false THEN RETURN; END IF;


z_id_object  := xm.f_json_nn_int8  ('IdItem',      v_req);
z_id_mov     := xm.f_json_nn_int8  ('IdMov',       v_req);
z_array      := xm.f_json_text     ('ArrayItems',  v_req);

---------------------------------------------------------------------------------------------------------------------------------------------------------

b_access     := ro.is_admin_or_deputy(i_invoker) OR ro.is_w_chief(i_invoker) OR ro.is_w_manager(i_invoker);

IF (b_access = false) then
  o_error  := 60049;
  x_msg    := 'You do not have permission to remove items from the list of transfer';
  o_res    := xm.f_return_code(o_error, 0,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;

---------------------------------------------------------------------------------------------------------------------------------------------------------
IF z_id_object > 0 THEN   z_array := z_id_object::TEXT;  END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------

create temporary table temp_array_items ( id_item BIGINT NOT NULL PRIMARY KEY, id_request TEXT NOT NULL ) ON COMMIT DROP;

INSERT INTO temp_array_items (id_item, id_request)
SELECT x.id_item_as_text::BIGINT, x.id_request
FROM
  (
    SELECT DISTINCT UNNEST(string_to_array(z_array,',')) as id_item_as_text, x_code as id_request
  ) x
  INNER JOIN (select * from wms.mvtx WHERE id_mov = z_id_mov) f ON x.id_item_as_text::BIGINT = f.id_item;


IF NOT EXISTS ( Select * from wms.w_item a inner join temp_array_items b on a.id_item = b.id_item and b.id_request = x_code ) THEN
  o_error  := 60019;
  x_msg    := 'The items you specified were not found';
  o_res    := xm.f_return_code(o_error, 0,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;



---- Правило 1. Удалять можно только те предметы, которые находятся в статусе "DRAFT" (т.е. само действие не было совершено) ----
IF

  EXISTS ( Select * from (select * from wms.mvtx   where id_mov = z_id_mov) a   inner join temp_array_items b on a.id_item = b.id_item and a.flag_action != 0 and b.id_request = x_code )
    OR
  EXISTS ( Select * from (select * from wms.h_item where id_mov = z_id_mov) a   inner join temp_array_items b on a.id_item = b.id_item and a.flag_action != 0 and b.id_request = x_code )

THEN
  o_error  := 60052;
  x_msg    := 'You cannot remove items from the list that have already been transferred';
  x_note   := 'You must first cancel the transfer operation';
  o_res    := xm.f_return_code(o_error, 0,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;




---- Правило 2. Удалять можно только те предметы, относятся ровно к одному ID_MOV ----

SELECT COUNT(*) INTO x_count1 FROM temp_array_items WHERE id_request = x_code;
SELECT COUNT(*) INTO x_count2 FROM (select * from wms.mvtx where id_mov = z_id_mov) a inner join temp_array_items b on a.id_item = b.id_item WHERE b.id_request = x_code;

IF ( x_count2 != x_count1 ) THEN
  o_error  := 60052;
  x_msg    := 'All of the items you specify must belong to the same list of transfer';
  x_note   := 'Some of the items you specified belong to different lists of transfer';
  o_res    := xm.f_return_code(o_error, 0,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;



SELECT COUNT(*), MAX(id_mov), MIN(id_mov)  INTO x_count1, x_max, x_min FROM
  (
    /* Пытаемся найти id_mov к которому относятся все указанные пользователем предметы (это должен быть ровно один id_mov, а иначе - это нарушение логики) */
    select
      distinct a.id_mov
    FROM
      (select * from wms.mvtx where id_mov = z_id_mov) a
      inner join
      temp_array_items b on a.id_item = b.id_item AND a.flag_action = 0 and b.id_request = x_code
  ) x;

x_min := COALESCE( x_min, 0 );
x_max := COALESCE( x_max, 0 );

IF ( x_min = 0 )  OR  ( x_max = 0 ) THEN ---- Вообще-то этой ошибки не может быть в принципе ----
  o_error  := 60052;
  x_msg    := 'Could not find a document containing a list of items to transfer';
  x_note   := x_empty;
  o_res    := xm.f_return_code(o_error, 0,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;



---- Правило 3. ID_MOV указанный пользователем и ID_MOV предметов для удаления должны быть равны ----
IF (z_id_mov != x_min) OR (z_id_mov != x_max) OR (x_min != x_max) THEN
  o_error  := 60052;
  x_msg    := 'The "Transfer" object you specified does not match the items you specified';
  x_note   := x_empty;
  o_res    := xm.f_return_code(o_error, 0,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;


---- Правило 4. ID_MOV указанный пользователем для каждого удаляемого предмета должен быть последним в смысле хронологии событий ----
IF EXISTS(select * from temp_array_items where wms.f_item_history_last_id_mov(id_item) != z_id_mov) THEN
  o_error  := 60052;
  x_msg    := 'Among the items you specified are found items for which this "Transfer" is not the last action';
  x_com    := 'The deletion will not be performed';
  x_note   := 'Before removing items from the list, all operations on these items should be cancelled in reverse chronological order';
  o_res    := xm.f_return_code(o_error, 0,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;



WITH deleted_items AS
(
 DELETE
   FROM   wms.mvtx  USING temp_array_items
     WHERE
       wms.mvtx.id_item = temp_array_items.id_item
        AND
       wms.mvtx.flag_action = 0
        AND
       temp_array_items.id_request = x_code
        AND
       wms.mvtx.id_mov = z_id_mov
     RETURNING      wms.mvtx.id_item
)

select  string_agg( id_item::TEXT, ',' ), count(*) into x_com, x_rows_affected    from deleted_items;


DELETE
FROM   wms.h_item  USING temp_array_items
WHERE
  wms.h_item.id_item = temp_array_items.id_item
  AND
  wms.h_item.flag_action = 0
  AND
  temp_array_items.id_request = x_code
  AND
  wms.h_item.id_mov = z_id_mov;



---- С помощью курсора пройдёмся по каждой записи из массива и обновим данные для wms.w_item ----
DECLARE
  cursor1 CURSOR FOR  SELECT * FROM temp_array_items WHERE id_request = x_code ORDER BY id_item;
  record1 RECORD;
BEGIN
  OPEN cursor1;
  LOOP

    FETCH cursor1 INTO record1; EXIT WHEN NOT FOUND;

    CALL wms.p_item_update_history ( v_id_item => record1.id_item, v_throw_exception => TRUE, v_id_mov => x_id_mov );

  END LOOP;
  CLOSE cursor1;
END;




---- Теперь вычисляем изменения в объекте "Движение ---> Перемещение" ----
call wms.p_mvt_calculate_inner ( vi_mov  := z_id_mov );


DELETE FROM temp_array_items WHERE id_request = x_code;

---------------------------------------------------------------------------------------------------------------------------------------------------------

x_pak   := wms.js_mvt_by_id(i_lang,z_id_mov);  ---- Выбираем один объект "Перемещение" ----

o_res   := xm.f_return_code(0, x_rows_affected, 0,x_msg, x_note, v_req, x_empty, x_com);

o_res   := xm.f_return_code_add (o_res, x_pak, 1, 1, 0, wms.gc_mv_transfer() );

/* =================================================================================================================================================== */

EXCEPTION  WHEN OTHERS THEN GET STACKED DIAGNOSTICS

 x_msg   = MESSAGE_TEXT, x_state = RETURNED_SQLSTATE, x_e1 = PG_EXCEPTION_HINT, x_e2 = PG_EXCEPTION_DETAIL,  x_e3 = PG_EXCEPTION_CONTEXT,  x_t1 = SCHEMA_NAME, x_t2 = TABLE_NAME, x_t3 = COLUMN_NAME, x_t4 = PG_DATATYPE_NAME, x_t5 = CONSTRAINT_NAME; 
 x_exc   = x_e3 || ' ' || TRIM( REPLACE ( x_e1 || '; ' || x_e2, '; ;', '') ); x_table = TRIM( REPLACE ( x_t1 || '; ' || x_t2 || '; ' || x_t3 || '; ' || x_t4 || '; ' || x_t5, '; ;', '') );
 o_error := xm.f_get_id_msg ( x_msg, 60015, true );

CALL xm.p_event
  (
  v_id_person => i_invoker,
  v_id_lang   => 0,
  v_id_msg    => o_error,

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