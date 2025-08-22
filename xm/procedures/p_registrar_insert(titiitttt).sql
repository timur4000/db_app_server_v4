CREATE PROCEDURE xm.p_registrar_insert(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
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

 x_proc        TEXT     := 'xm.p_registrar_insert'; b_access BOOLEAN;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 x_mode         TEXT := 'INSERT';

 z_id_reg       BIGINT;
 z_id_type      INTEGER;
 z_id_status    INTEGER;
 z_id_device    INTEGER;

 z_code         TEXT;
 z_name         TEXT;
 z_note         TEXT;
 
 v_code_entity  TEXT := cx.entity_registrar();  ---- ! ! ! ! ! ! ! ----

BEGIN

/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

b_access :=
    ro.is_hr_chief  (i_invoker)       OR
    ro.is_sec_admin (i_invoker)       OR
    ro.is_deputy    (i_invoker)       OR
    ro.is_w_chief   (i_invoker) ;

IF b_access = false THEN
  o_error := 60009; x_msg := 'You do not have permission to add a registrar device';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;


x_mode  := UPPER( xm.f_json_string('TypeRequest',    '', v_req) );
if (POSITION('UPDATE' IN x_mode) > 0) then x_mode = 'UPDATE'; end if;

z_id_device     := xm.f_json_nn_int4  ('IdDevice',         v_req);
z_id_status     := xm.f_json_nn_int4  ('IdStatus',         v_req);
z_id_type       := xm.f_json_nn_int4  ('IdTypeRegistrar',  v_req);

z_code          := xm.f_json_text     ('CodeDevice',       v_req);
z_name          := xm.f_json_text     ('NameDevice',       v_req);
z_note          := xm.f_json_text     ('NoteDevice',       v_req);








if exists
  (
    select * from xm.t_registrar where  f_code = z_code
      and
      f_code != x_empty
      and		( ( x_mode = 'INSERT' ) OR ( x_mode = 'UPDATE' and id_object != z_id_device )	)
  )
then
  o_error  := 60043;
  x_msg    := 'The value of the "Code" property you specified is already in use by another object';
  o_res    := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
return; end if;
---------------------------------------------------------------------------------------------------------------------------------------------------------
if (z_name = '') then
  o_error  := 60041;
  x_msg    := 'The object name must not be empty';
  o_res    := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
return; end if;
---------------------------------------------------------------------------------------------------------------------------------------------------------
if x_mode = 'UPDATE' and z_id_device = 0 then
  o_error  := 60041;
  x_msg := 'You cannot edit an object with an ID equal to zero';
  o_res    := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
return; end if;
--------------------------------------------------------------------------------------------------------------------------------------------------------
if (z_code = '') then
  o_error  := 60041;
  x_msg := 'The value of the "Code" property must not be empty';
  o_res    := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
return; end if;
--------------------------------------------------------------------------------------------------------------------------------------------------------
if (x_mode = 'UPDATE' and not exists(select * from xm.t_registrar where id_object = z_id_device)) then
  o_error  := 60019;
  x_msg    := 'The object you specified was not found';
  o_res    := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
return; end if;
--------------------------------------------------------------------------------------------------------------------------------------------------------



--------------------------------------------------------------------------------------------------------------------------------------------------------
IF x_mode = 'INSERT' THEN

  z_id_reg := xm.f_create_new_id_reg (0, v_code_entity );

  INSERT INTO xm.t_registrar ( id_reg, id_type, id_status, f_code ) VALUES (z_id_reg, z_id_type, z_id_status,  z_code )
  RETURNING   id_object    INTO    z_id_device;

  INSERT INTO xm.t_registrar_txt (id_object, id_lang, f_name, f_note) VALUES (z_id_device, i_lang, z_name, z_note);

  b_access := xm.f_register_id_object_after_creating(z_id_reg, 0, v_code_entity, z_id_device, true);

END IF;





IF x_mode = 'UPDATE' THEN

  --------------------------------------------------------------------------------------------------------------------
  if z_name != x_empty and length(z_name) > 0 then
    update xm.t_registrar_txt  set f_name = z_name  where f_name != z_name and id_object = z_id_device;
  end if;
  --------------------------------------------------------------------------------------------------------------------
  update xm.t_registrar_txt  set f_note = z_note  where f_note != z_note and id_object = z_id_device;
  --------------------------------------------------------------------------------------------------------------------
  update xm.t_registrar      set f_code = z_code  where f_code != z_code and id_object = z_id_device;
  --------------------------------------------------------------------------------------------------------------------
    
  --------------------------------------------------------------------------------------------------------------------
  update xm.t_registrar   set id_type   = z_id_type     where id_type   != z_id_type   and id_object = z_id_device;
  --------------------------------------------------------------------------------------------------------------------
  update xm.t_registrar   set id_status = z_id_status   where id_status != z_id_status and id_object = z_id_device;
  --------------------------------------------------------------------------------------------------------------------

END IF;



call xm.p_registrar_select_inner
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

    v_id_device  := z_id_device,
    v_count      := 0,
    v_limit      := 0,
    v_offset     := 0
);








o_error := 0;

o_res   := xm.f_return_code(o_error, z_id_device, 0, x_msg, x_note, v_req, x_empty, x_com);

o_res   := xm.f_return_code_add(o_res, x_pak, 1, 1, 0, 'Registrar');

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