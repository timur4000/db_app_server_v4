CREATE PROCEDURE xm.procedure_database_maintenance()
    LANGUAGE plpgsql
    AS $$
DECLARE

 x_msg	       TEXT := '';
 x_exc		     TEXT := '';
 x_req         TEXT := '';
 x_pak         TEXT := '';
 x_com         TEXT := '';
 x_note		     TEXT := '';
 x_table	     TEXT := '';
 x_state       TEXT := '';
 x_empty       TEXT := '';

 x_id_user     INTEGER  := 0;
 x_id_msg      INTEGER  := 0; 

 x_proc        TEXT     := 'xm.procedure_database_maintenance'; 
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 x_records1     INTEGER;
 x_records2     INTEGER;

BEGIN

/* =================================================================================================================================================== */



SELECT COUNT(*) INTO x_records1 FROM xm.a_lang;

SELECT COUNT(*) INTO x_records2 FROM xm.a_lang a1 INNER JOIN xc.c_lang a2 on a1.id_object = a2.id_object AND a1.f_code = a2.f_code;

IF (x_records1 != x_records2) OR (x_records1 = 0) THEN

    CALL xm.p_event
    (
    v_id_person    => x_id_user,
    v_id_lang      => x_id_lang,
    v_id_msg       => 60001,
    
    v_id_log_level => cn.log_level_error(),
    v_id_entity    => 0,
    v_id_object    => 0,
    v_id_reg       => 0::BIGINT,
    
    v_code_entity  => x_empty,
    v_code_object  => x_empty,
    v_code_lang    => x_empty,
    v_name_object  => x_empty,
    v_desc_object  => x_empty,
    v_prop_object  => x_empty,
    v_text_event   => 'Inconsistencies were detected in the following tables: "xm"."a_lang", "xc"."c_lang"',
    v_note_event   => x_empty,
    v_code_request => x_empty,
    
    v_request      => x_empty,
    v_module       => x_proc,
    
    v_state        => x_empty,
    v_exc          => 'ERROR! The list of languages supported by the information system does not correspond to the directory of languages from the list of classifiers of the information system.',
    v_table        => 'xc.c_lang',
    v_id_event     => 0
    );

END IF;










CALL xm.p_event
(
v_id_person    => x_id_user,
v_id_lang      => x_id_lang,
v_id_msg       => 0,

v_id_log_level => cn.log_level_info(),
v_id_entity    => 0,
v_id_object    => 0,
v_id_reg       => 0::BIGINT,

v_code_entity  => x_empty,
v_code_object  => x_empty,
v_code_lang    => x_empty,
v_name_object  => x_empty,
v_desc_object  => x_empty,
v_prop_object  => x_empty,
v_text_event   => x_empty,
v_note_event   => x_empty,
v_code_request => x_empty,

v_request      => x_empty,
v_module       => x_proc,

v_state        => x_empty,
v_exc          => x_empty,
v_table        => x_empty,
v_id_event     => 0
);


/* =================================================================================================================================================== */

EXCEPTION  WHEN OTHERS THEN GET STACKED DIAGNOSTICS  x_msg = MESSAGE_TEXT, x_state = RETURNED_SQLSTATE, x_e1 = PG_EXCEPTION_HINT, x_e2 = PG_EXCEPTION_DETAIL,  x_e3 = PG_EXCEPTION_CONTEXT,  x_t1 = SCHEMA_NAME, x_t2 = TABLE_NAME, x_t3 = COLUMN_NAME, x_t4 = PG_DATATYPE_NAME, x_t5 = CONSTRAINT_NAME; x_exc   = x_e3 || ' ' || TRIM( REPLACE ( x_e1 || '; ' || x_e2, '; ;', '') ); x_table = TRIM( REPLACE ( x_t1 || '; ' || x_t2 || '; ' || x_t3 || '; ' || x_t4 || '; ' || x_t5, '; ;', '') );
 

 CALL xm.p_event 
 (
 v_id_person    => 0, 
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
 v_code_request => x_empty,

 v_request      => x_req,
 v_module       => x_proc, 

 v_state        => x_state,
 v_exc          => x_exc,
 v_table        => x_table,
 v_id_event     => 0      
 );

END
$$;