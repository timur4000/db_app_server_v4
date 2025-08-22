CREATE PROCEDURE xm.p_user_group_update(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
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
 x_proc        TEXT     := 'xm.p_user_group_update';  b_access      BOOLEAN := FALSE;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 x_list_of_id            TEXT    := x_empty; ---- Список идентификаторов через запятую ----
 x_column_name           TEXT    := x_empty;
 x_column_value          TEXT    := x_empty;
 x_value_int32           INTEGER := 0;
 x_rows_affected         INTEGER := 0;
 b_value_must_be_int32   BOOLEAN := FALSE;

 x_res_list TEXT;
 x_res_json TEXT;
  
BEGIN
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

x_column_name     := xm.f_json_text       ( 'ColumnName',    v_req ) ;
x_column_value    := xm.f_json_text       ( 'ColumnValue',   v_req ) ;
x_list_of_id      := xm.f_json_text       ( 'Data',          v_req ) ;
x_value_int32     := fn.text_to_integer   ( x_column_value,    -1 ) ;

b_access := ro.is_sec_admin(i_invoker) OR ro.id_s_deputy(i_invoker) OR ro.is_hr_chief() ;

IF b_access = false THEN
  o_error := 60009; x_msg := 'You have no permission to change properties of person accounts';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;

x_list_of_id = REPLACE(x_list_of_id, ' ', x_empty);
x_list_of_id = REPLACE(x_list_of_id, '[', x_empty);
x_list_of_id = REPLACE(x_list_of_id, ']', x_empty);

IF x_list_of_id = x_empty THEN
  o_error  := 60041;
  x_msg    := 'You did not select any records';
  o_res    := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req);
RETURN; END IF;

b_value_must_be_int32 = x_column_name IN ('IdStatus', 'IdPosition', 'IdCategory', 'IdNationality', 'IdGender', 'IdUnit', 'IdCountry');

IF b_value_must_be_int32 AND x_value_int32 < 0 THEN
  o_error  := 60041;
  x_msg    := 'Incorrect property value';   x_note   := x_column_value;   x_com    := 'The property value must be a positive integer';
  o_res    := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;




-----------------------------------------------------------------------------------------------------------------------------
IF x_column_name = 'IdStatus' THEN
  
  IF EXISTS ( select * from xm.a_status WHERE id_object = x_value_int32 AND id_object >= 0 ) THEN

    WITH updated_rows AS
    (
     UPDATE xm.h_person
       SET id_status = x_value_int32
       WHERE
         id_person::TEXT IN (SELECT DISTINCT (x) FROM UNNEST(STRING_TO_ARRAY(x_list_of_id, ',')) x)
         AND
         id_person != i_invoker ---- Нельзя менять статус самому себе ---
         AND
         f_login !=
         xn.text_sys_builtin_administrator() ---- Нельзя менять статус встроенного администратора ---
       RETURNING id_person
    )
    SELECT   string_agg(id_person::TEXT, ','),        json_agg(id_person),    COUNT(*)
    INTO     x_res_list,                              x_res_json,             x_rows_affected
    FROM updated_rows;
  
  END IF;
  
END IF;

-----------------------------------------------------------------------------------------------------------------------------

IF x_column_name = 'IdPosition' THEN
  
  IF EXISTS ( select * from xc.c_position WHERE id_object = x_value_int32 AND id_object >= 0 ) THEN
    
    WITH updated_rows AS
    (
      UPDATE xm.h_person
        SET id_pos = x_value_int32
        WHERE id_person::TEXT IN (SELECT DISTINCT (x) FROM UNNEST(STRING_TO_ARRAY(x_list_of_id, ',')) x) RETURNING id_person
    )
    SELECT   string_agg(id_person::TEXT, ','),        json_agg(id_person),    COUNT(*)                        
    INTO     x_res_list,                              x_res_json,             x_rows_affected
    FROM updated_rows;

  END IF;
  
END IF;

-----------------------------------------------------------------------------------------------------------------------------
IF x_column_name = 'IdCategory' THEN
  IF EXISTS ( select * from xc.c_hr_cat WHERE id_object = x_value_int32 AND id_object >= 0 ) THEN

      WITH updated_rows AS
      (
      UPDATE xm.h_person
        SET id_staff = x_value_int32
          WHERE id_person::TEXT IN ( SELECT DISTINCT (x) FROM UNNEST( string_to_array(x_list_of_id, ',')) x ) RETURNING id_person
      )
      SELECT   string_agg(id_person::TEXT, ','),        json_agg(id_person),    COUNT(*)
      INTO     x_res_list,                              x_res_json,             x_rows_affected
      FROM updated_rows;
      
  END IF;
END IF;
-----------------------------------------------------------------------------------------------------------------------------
IF x_column_name = 'IdNationality' THEN
  IF EXISTS ( select * from  xc.c_nationality WHERE id_object = x_value_int32 AND id_object >= 0 ) THEN

      WITH updated_rows AS
      (
      UPDATE xm.h_person
        SET id_nat = x_value_int32
            WHERE id_person::TEXT IN ( SELECT DISTINCT (x) FROM UNNEST( string_to_array(x_list_of_id, ',')) x ) RETURNING id_person
      )
      SELECT   string_agg(id_person::TEXT, ','),        json_agg(id_person),    COUNT(*)
      INTO     x_res_list,                              x_res_json,             x_rows_affected
      FROM updated_rows;    
      
  END IF;
END IF;
-----------------------------------------------------------------------------------------------------------------------------
IF x_column_name = 'IdGender' THEN
  IF EXISTS ( select * from xc.c_gender WHERE id_object = x_value_int32 AND id_object >= 0 ) THEN

    WITH updated_rows AS
    (
    UPDATE xm.h_person
      SET id_gen = x_value_int32
        WHERE id_person::TEXT IN ( SELECT DISTINCT (x) FROM UNNEST( string_to_array(x_list_of_id, ',')) x ) RETURNING id_person
    )
    SELECT   string_agg(id_person::TEXT, ','),        json_agg(id_person),    COUNT(*)
    INTO     x_res_list,                              x_res_json,             x_rows_affected
    FROM updated_rows; 
    
  END IF;
END IF;
-----------------------------------------------------------------------------------------------------------------------------
IF x_column_name = 'IdUnit' THEN
  IF EXISTS ( select * from  xc.c_unit WHERE id_object = x_value_int32 AND id_object >= 0 ) THEN

    WITH updated_rows AS
    (
    UPDATE xm.h_person
      SET id_unit = x_value_int32
        WHERE id_person::TEXT IN ( SELECT DISTINCT (x) FROM UNNEST( string_to_array(x_list_of_id, ',')) x ) RETURNING id_person
    )
    SELECT   string_agg(id_person::TEXT, ','),        json_agg(id_person),    COUNT(*)
    INTO     x_res_list,                              x_res_json,             x_rows_affected
    FROM updated_rows;
    
  END IF;
END IF;
-----------------------------------------------------------------------------------------------------------------------------
IF x_column_name = 'IdCountry' THEN
  IF EXISTS ( select * from xc.c_country WHERE id_object = x_value_int32 AND id_object >= 0 ) THEN

    WITH updated_rows AS
    (
    UPDATE xm.h_person
      SET id_country = x_value_int32
        WHERE id_person::TEXT IN ( SELECT DISTINCT (x) FROM UNNEST( string_to_array(x_list_of_id, ',')) x ) RETURNING id_person
    )
    SELECT   string_agg(id_person::TEXT, ','),        json_agg(id_person),    COUNT(*)
    INTO     x_res_list,                              x_res_json,             x_rows_affected
    FROM updated_rows;
    
  END IF;
END IF;
-----------------------------------------------------------------------------------------------------------------------------


IF x_rows_affected = 0 THEN
  o_error  := 60001;
  x_msg    := 'No rows have been updated';  x_note   := '';  x_com    := '';
  o_res    := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;


o_error := 0;
o_res   := xm.f_return_code(o_error, x_rows_affected, 0,x_msg, x_note, v_req, x_pak, x_com);
o_res   := xm.f_return_code_add(o_res, x_res_json, 1, 1, o_error, 'ListOfPersonIdentifiers');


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