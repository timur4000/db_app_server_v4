CREATE PROCEDURE wms.p_mvt_insert(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
    LANGUAGE plpgsql
    AS $$
DECLARE

 x_msg	       TEXT := '';
 x_exc		     TEXT := '';
 x_pak         TEXT := '';
 x_com         TEXT := '';
 x_note		     TEXT := '';
 x_table	     TEXT := '';
 x_state       TEXT := '';
 x_empty       TEXT := '';
 x_id_event    BIGINT   := 0;
 x_proc        TEXT     := 'wms.p_mvt_insert';   b_access BOOLEAN := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;
 vi_entity     INTEGER; vi_reg BIGINT; b_flag BOOLEAN; vx_entity TEXT := cx.entity_mov_transfer();

 x_mode        TEXT := 'INSERT';

 b_code                     BOOLEAN := FALSE; ---- Пользователь указал пустой уникальный код объекта ----
 b_date                     BOOLEAN := FALSE; ---- Пользователь хочет поменять дату      перемещения ----

 b_change_location1         BOOLEAN := FALSE; ---- Намерение пользователя изменить начальное местоположение ----
 b_change_location2         BOOLEAN := FALSE; ---- Намерение пользователя изменить конечное  местоположение ----

 b_error_change_location1   BOOLEAN := FALSE; ---- Логически некорректная попытка изменить начальное местоположение ----
 b_error_change_location2   BOOLEAN := FALSE; ---- Логически некорректная попытка начальное местоположение ----

 z_id_mov        BIGINT := 0;
 z_id_batch      INTEGER;
 z_id_location1  INTEGER;
 z_id_location2  INTEGER;
 z_id_type       INTEGER;
 z_name          TEXT;
 z_code          TEXT;
 z_note          TEXT;
 z_date          TIMESTAMP(0);
  
BEGIN

/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

z_date           := xm.f_json_timestamp    ('DateMov',  CURRENT_DATE, v_req);

z_id_mov         := xm.f_json_nn_int8      ('IdMov',          v_req);
z_id_location1   := xm.f_json_nn_int4      ('IdLocation',     v_req);
z_id_location2   := xm.f_json_nn_int4      ('IdDestination',  v_req);

z_code           := xm.f_json_string_trim  ('Code',  v_req);
z_name           := xm.f_json_string_trim  ('Name',  v_req);
z_note           := xm.f_json_string_trim  ('Note',  v_req);

x_mode           := xm.f_request_mode_insert_or_update(v_req);

IF x_mode = 'INSERT' THEN
  z_id_mov := 0;
END IF;

b_access       := ro.is_admin_or_deputy(i_invoker) OR ro.is_w_chief(i_invoker) OR ro.is_w_manager(i_invoker);

IF (b_access = false) then
  o_error  := 60009;
  x_msg    := 'You do not have permission to perform this action';
  o_res    := xm.f_return_code(o_error, z_id_batch,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;





if x_mode = 'UPDATE' and not exists(select * from wms.mv_main t1 inner join wms.mvt t2 ON t1.id_mov = t2.id_mov where t1.id_mov = z_id_mov) THEN
  o_error  := 60041;
  x_msg  := 'Incorrect ID transfer';
  x_note := 'ID = ' || z_id_mov::TEXT;
  o_res    := xm.f_return_code(o_error, z_id_batch,  0,x_msg, x_note, v_req, x_pak, x_com);
return; end if;

IF z_id_location1 = z_id_location2 THEN
  o_error  := 60041;
  x_msg    := 'The start and end locations must not be the same';
  o_res    := xm.f_return_code(o_error, z_id_batch,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;

IF z_id_location1 < 1 THEN
  o_error  := 60041;
  x_msg    := 'The original location is not correct';
  o_res    := xm.f_return_code(o_error, z_id_batch,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;

IF z_id_location2 < 1 THEN
  o_error  := 60041;
  x_msg    := 'The destination location is not correct';
  o_res    := xm.f_return_code(o_error, z_id_batch,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;

---------------------------------------------------------------------------------------------------------------------------------------------------------
if (z_code = x_empty) then
  z_code := fx.random_code(10);
  b_code := true;
end if;
---------------------------------------------------------------------------------------------------------------------------------------------------------
if wms.f_mv_code_exists(z_id_mov, z_code) then
  o_error  := 60041;
  x_msg := 'The value of the "Code" property you specified is already in use by another object';
  o_res    := xm.f_return_code(o_error, z_id_mov,  0,x_msg, x_note, v_req, x_pak, x_com);
  return; end if;
---------------------------------------------------------------------------------------------------------------------------------------------------------
z_name := fx.not_null( TRIM(z_name) );
if (z_name = x_empty) then
  o_error  := 60057;
  x_msg    := 'The "Name" property must not be empty';
  o_res    := xm.f_return_code(o_error, z_id_mov,  0,x_msg, x_note, v_req, x_pak, x_com);
return; end if;
---------------------------------------------------------------------------------------------------------------------------------------------------------


---------------------------------------------------------------------------------------------------------------------------------------------------------
if z_date > d_current OR z_date < d_current - INTERVAL '100 years' then
  z_date = d_current;
END IF;
---------------------------------------------------------------------------------------------------------------------------------------------------------

b_date     := (x_mode = 'UPDATE') AND EXISTS(Select * From wms.mv_main WHERE id_mov = z_id_mov AND d_mov != z_date );


if (b_date) AND EXISTS(Select * From wms.mvtx WHERE id_mov = z_id_mov)
THEN
  o_error  := 60041;
  x_msg    := 'You cannot change the date of transfer if items have already been added to the list of transfer';
  o_res    := xm.f_return_code(o_error, z_id_mov,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;


b_change_location1 := (x_mode = 'UPDATE') AND EXISTS (Select * From wms.mv_main Where id_mov = z_id_mov AND id_location != z_id_location1);
b_change_location2 := (x_mode = 'UPDATE') AND EXISTS (Select * From wms.mvt     WHERE id_mov = z_id_mov AND id_dest     != z_id_location2);



---- Исходное местоположение менять нельзя если предметы записаны на трансфер (не важно при этом чему равен flag_action) ----
b_error_change_location1 := b_change_location1 AND  EXISTS (Select * From wms.mvtx  WHERE id_mov = z_id_mov);

---- Новое местоположение менять нельзя если предметы записаны на трансфер и flag_action хотя бы у одного уже не равен нулю ----
b_error_change_location2 := b_change_location2 AND  EXISTS (Select * From wms.mvtx  WHERE id_mov = z_id_mov AND flag_action != 0);


if (b_error_change_location1) ---- Пользователь хочет изменить местоположение (начальное), но при этом предметы уже записаны на трансфер ----
THEN
  o_error  := 60041;
  x_msg    := 'You cannot change the source location if items have already been added to the list of transfer';
  o_res    := xm.f_return_code(o_error, z_id_mov,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;

if (b_error_change_location2) ---- Пользователь хочет изменить местоположение (конечное), но при этом предметы уже записаны на трансфер ----
THEN
  o_error  := 60041;
  x_msg    := 'You cannot change the destination if objects have already been added to the transfer list and some object has already been transferred';
  x_note   := 'One item on the list has already been moved from one location to another location';
  o_res    := xm.f_return_code(o_error, z_id_mov,  0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;





/* ====================================================================================================================================================== */

if x_mode = 'INSERT' THEN

  z_id_type := wms.f_mv_type_transfer();

  vi_reg := xm.f_create_new_id_reg(vi_entity, vx_entity, true);

  INSERT INTO wms.mv_main
  (
    id_type,    id_reg,    id_person,     d_mov,  id_location,   f_code
  )
  VALUES
  (
  z_id_type, vi_reg,  i_invoker,   z_date, z_id_location1,  z_code
  )
  RETURNING id_mov  INTO  z_id_mov;

  b_flag := xm.f_register_id_object_after_creating(vi_reg, vi_entity, vx_entity, z_id_mov, true);

  INSERT INTO wms.mv_main_txt (id_mov, id_lang, f_name, f_note) VALUES (z_id_mov, i_lang, z_name, z_note);

  INSERT INTO wms.mvt ( id_mov, id_dest ) VALUES ( z_id_mov, z_id_location2 );

end if;

/* ====================================================================================================================================================== */



/* ====================================================================================================================================================== */

if (x_mode = 'UPDATE') THEN

  UPDATE wms.mv_main SET f_code = z_code WHERE id_mov = z_id_mov;

  INSERT INTO wms.mv_main_txt (id_mov, id_lang, f_name, f_note) VALUES (z_id_mov, i_lang, z_name, z_note) ON CONFLICT DO NOTHING;
  UPDATE      wms.mv_main_txt SET f_name = z_name, f_note = z_note WHERE id_mov = z_id_mov and id_lang = i_lang;

end if;

IF b_code AND (  NOT EXISTS( SELECT * FROM wms.mv_main where f_code = z_id_mov::TEXT ) )  THEN
  UPDATE wms.mv_main SET f_code = z_id_mov::TEXT WHERE id_mov = z_id_mov;
END IF;

/* ====================================================================================================================================================== */





/* ====================================================================================================================================================== */
---- Изменение начального местоположения требует отдельной обработки ----
if (b_change_location1) AND (NOT EXISTS(Select * From wms.mvtx  WHERE id_mov = z_id_mov)) THEN

  UPDATE wms.mv_main  SET id_location = z_id_location1 WHERE id_mov = z_id_mov;

  IF EXISTS(Select * From wms.mvtx WHERE id_mov = z_id_mov) THEN
    RAISE EXCEPTION 'Failed to change a source location';
  END IF;

END IF;

---- Изменение конечного местоположения требует отдельной обработки ----
if (b_change_location2) AND (NOT EXISTS(Select * From wms.mvtx  WHERE id_mov = z_id_mov AND flag_action != 0)) THEN

  UPDATE wms.mvt  SET id_dest = z_id_location2  WHERE id_mov = z_id_mov;

  IF EXISTS(Select * From wms.mvtx WHERE id_mov = z_id_mov AND flag_action != 0) THEN
    RAISE EXCEPTION 'Failed to change a destination location';
  END IF;

END IF;
/* ====================================================================================================================================================== */



/* ====================================================================================================================================================== */
---- Изменение даты требует отдельной обработки ----
if (b_date) AND ( NOT EXISTS(Select * From wms.mvtx WHERE id_mov = z_id_mov) ) THEN

  UPDATE wms.mv_main  SET d_mov = z_date  WHERE id_mov = z_id_mov;

  IF EXISTS(Select * From wms.mvtx WHERE id_mov = z_id_mov)  THEN
    RAISE EXCEPTION 'Failed to change the date of the transfer';
  END IF;

END IF;
/* ====================================================================================================================================================== */






---------------------------------------------------------------------------------------------------------------------------------------------------------
x_pak := wms.js_mvt_by_id(i_lang, z_id_mov);
---------------------------------------------------------------------------------------------------------------------------------------------------------
o_res := xm.f_return_code(o_error, z_id_mov,  0,x_msg, x_note, v_req, x_empty, x_com);
---------------------------------------------------------------------------------------------------------------------------------------------------------
o_res := xm.f_return_code_add(o_res, x_pak, 1,1, o_error, wms.gc_mv_transfer() );
---------------------------------------------------------------------------------------------------------------------------------------------------------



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