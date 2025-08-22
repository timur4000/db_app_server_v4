CREATE PROCEDURE wms.p_mvax_delete(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
    LANGUAGE plpgsql
    AS $$
DECLARE ---- Удаление одного или нескольких предметов из списка на поступление ----

 x_msg	       TEXT := '';
 x_exc		     TEXT := '';
 x_pak         TEXT := '';
 x_com         TEXT := '';
 x_note		     TEXT := '';
 x_table	     TEXT := '';
 x_state       TEXT := '';
 x_empty       TEXT := '';
 x_id_event    BIGINT   := 0;
 x_proc        TEXT     := 'wms.p_mvax_delete';  b_access BOOLEAN := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 x_code           TEXT;
 z_array          TEXT;
  
 z_id_reg         BIGINT;
 z_id_deleted     BIGINT;

 z_id_object      BIGINT;
 z_id_mov         BIGINT;

 x_count          BIGINT;
 x_rows_affected  BIGINT;
 x_array_deleted  TEXT := ''::TEXT;

 b_flag           BOOLEAN;
 vi_entity        INTEGER;
 vx_entity        TEXT := cx.entity_wms_item();

 rec_item_to_delete   RECORD;

BEGIN
  
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access, x_code); IF b_access = false THEN RETURN; END IF;

z_id_object  := xm.f_json_int8  ('IdItem',    v_req);
z_array      := xm.f_json_text  ('ArrayItems',   v_req);
b_access     := ro.is_admin_or_deputy(i_invoker) OR ro.is_w_chief(i_invoker) OR ro.is_w_manager(i_invoker);

IF (b_access = false) then
  o_error  := 60009;
  x_msg    := 'You do not have permission to remove items from the list';
  o_res    := xm.f_return_code(o_error, 0,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;

IF z_id_object > 0 THEN   z_array := z_id_object::TEXT;  END IF;

---------------------------------------------------------------------------------------------------------------------------------------------------------

create temporary table temp_array_items ( id_item BIGINT NOT NULL PRIMARY KEY, id_request TEXT NOT NULL ) ON COMMIT DROP;

INSERT INTO temp_array_items (id_item, id_request)
SELECT x.id_item_as_text::BIGINT, x.id_request
FROM
  (
    SELECT DISTINCT UNNEST(string_to_array(z_array,',')) as id_item_as_text, x_code as id_request
  ) x;


IF NOT EXISTS ( Select * from wms.w_item a inner join temp_array_items b on a.id_item = b.id_item and b.id_request = x_code ) THEN
  o_error  := 60019;
  x_msg    := 'The items you specified were not found';
  o_res    := xm.f_return_code(o_error, 0,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;

IF EXISTS ( Select * from wms.mvtx a inner join temp_array_items b on a.id_item = b.id_item and b.id_request = x_code ) THEN
  o_error  := 60052;
  x_msg    := 'One or more items were recorded for transfer';
  x_note   := 'Before deleting an object, you must cancel all operations with it';
  o_res    := xm.f_return_code(o_error, 0,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;

IF EXISTS ( Select * from wms.mvcx a inner join temp_array_items b on a.id_item = b.id_item and b.id_request = x_code ) THEN
  o_error  := 60052;
  x_msg    := 'One or more items were recorded for consumption';
  x_note   := 'Before deleting an object, you must cancel all operations with it';
  o_res    := xm.f_return_code(o_error, 0,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;

IF EXISTS ( Select * from wms.w_item a inner join temp_array_items b on a.id_item = b.id_item AND a.flag_arrival > 0 and b.id_request = x_code ) THEN
  o_error  := 60052;
  x_msg    := 'Before you can delete an item, you must first cancel its arrival in the warehouse';
  x_note   := x_empty;
  o_res    := xm.f_return_code(o_error, 0,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;


IF EXISTS ( Select * from wms.h_item a inner join temp_array_items b on a.id_item = b.id_item AND b.id_request = x_code ) THEN
  o_error  := 60052;
  x_msg    := 'Before you can delete an item, you must first cancel its arrival in the warehouse';
  x_note   := '';
  o_res    := xm.f_return_code(o_error, 0,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;




SELECT COUNT(*), MIN(id_mov) /* It does not matter MIN or MAX  it should be only one value */ INTO x_count, z_id_mov FROM
  (
    select distinct a.id_mov FROM wms.w_item a
           inner join      temp_array_items b on a.id_item = b.id_item AND a.flag_arrival = 0 and b.id_request = x_code
  ) x;

IF x_count > 1 THEN
  o_error  := 60052;
  x_msg    := 'All of the items you specify must belong to the same list of arrived items';
  x_note   := 'Some of the items you specified belong to different list of arrived items';
  o_res    := xm.f_return_code(o_error, 0,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;

z_id_mov := COALESCE( z_id_mov, 0 );

IF z_id_mov = 0 THEN ---- Вообще-то этой ошибки не может быть в принципе ----
  o_error  := 60019;
  x_msg    := 'Could not find a document containing a list of arrived items';
  x_note   := x_empty;
  o_res    := xm.f_return_code(o_error, 0,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;













  

  ------- Перебираем в цикле все строки таблицы temp_array_items -------

  FOR rec_item_to_delete IN SELECT * FROM temp_array_items WHERE temp_array_items.id_request = x_code ORDER BY id_item LOOP ---- Используем цикл FOR для перебора строк ----

     z_id_deleted := 0; z_id_reg := 0;

     IF EXISTS ( select * from wms.w_item where id_item = rec_item_to_delete.id_item AND flag_arrival = 0 ) THEN

       ---- Проверка на наличие вложений ----
       IF EXISTS(select * from xm.v_attachment_v2 where code_entity = vx_entity AND id_object = rec_item_to_delete.id_item) THEN

         call xm.p_attachment_delete_inner ---- Пришло время удалить все вложения данного объекта ----
            (
             o_list      := x_pak,
             o_res       := o_res,
             o_error     := o_error,
             v_info      := v_info,
             i_invoker   := i_invoker,
             i_lang      := i_lang,
             v_lang      := v_lang,
             v_key       := v_key,
             v_req       := v_req,
             v_code      := v_code,

             vi_attachment := 0,
             vi_reg        := 0,
             vx_entity     := vx_entity,
             vi_object     := rec_item_to_delete.id_item
            );

         IF (o_error != 0) OR EXISTS(select * from xm.v_attachment_v2 where code_entity = vx_entity AND id_object = rec_item_to_delete.id_item) THEN
           o_error := 60054; x_msg := 'Failed to delete attachments of the specified item';
           o_res   := xm.f_return_code(o_error, rec_item_to_delete.id_item, 0,x_msg, x_note, v_req);
          return; end if;

       END IF;

       DELETE FROM xm.t_text_prop   WHERE id_entity = vi_entity AND id_object = rec_item_to_delete.id_item;

       DELETE  FROM  wms.w_item WHERE id_item = rec_item_to_delete.id_item AND flag_arrival = 0
          RETURNING  wms.w_item.id_item, wms.w_item.id_reg INTO z_id_deleted, z_id_reg;


     END IF;



      IF (z_id_deleted > 0) AND (z_id_reg > 0) THEN

        x_rows_affected := x_rows_affected + 1;

        x_array_deleted := x_array_deleted || z_id_deleted::TEXT || ',';

        b_flag  := xm.f_register_id_object_after_deleting(z_id_reg, vi_entity, vx_entity, z_id_deleted, TRUE);

      END IF;

  END LOOP;








---- Теперь вычисляем изменения в объекте "Движение ---> Поступление" ----

call wms.p_mva_calculate_inner (vi_mov := z_id_mov);


DELETE FROM temp_array_items WHERE id_request = x_code;

---------------------------------------------------------------------------------------------------------------------------------------------------------

x_pak   := wms.js_mva_by_id(i_lang,z_id_mov); ---- Выбираем один объект "Поступление" ----

o_res   := xm.f_return_code(0, x_rows_affected, 0,x_msg, x_note, v_req);

o_res   := xm.f_return_code_add(o_res, x_pak, 1, 1, 0, wms.gc_mv_arrival());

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