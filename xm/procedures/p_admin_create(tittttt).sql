CREATE PROCEDURE xm.p_admin_create(INOUT o_res text, INOUT o_error integer, IN v_password_hash text, IN v_salt_hash text, IN v_person_sn text, IN v_person_fn text, IN v_person_pn text)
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
 x_id_event    BIGINT;
 x_proc        TEXT     := 'xm.p_admin_create'; 
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT; 

 x_id_reg          BIGINT;
 x_id_role_admin   INTEGER;
 x_id_status       INTEGER := fn.status_active();
 x_built_in_login  TEXT    := xn.text_sys_builtin_administrator();
  
BEGIN
  
/* =================================================================================================================================================== */

    IF NOT EXISTS(SELECT * FROM xm.h_person WHERE id_person=0) THEN ---- Этого не должно быть так как объект с идентификатором "ноль" добавляется на этапе разработки БД ----
          
      ALTER TABLE xm.h_person ALTER COLUMN id_resp DROP NOT NULL;
            
      INSERT INTO xm.h_person (id_person, id_status, id_unit, id_pos, id_staff, id_gen, id_country, id_nat, id_resp, id_reg, flag_sa, d_birth,          f_login,   f_pwd_hash, f_salt_hash)
      VALUES                  (0,         0,         0,       0,      0,        0,      0,          0,      null,    0,      TRUE,    '19010101'::DATE, 'unknown', '?',        '?');
         
      UPDATE xm.h_person SET id_resp = 0 WHERE id_person = 0;
      ALTER TABLE xm.h_person ALTER COLUMN id_resp SET NOT NULL;
           
    END IF;
    
    

    IF NOT EXISTS(SELECT * FROM xm.h_person WHERE f_login = x_built_in_login) THEN 

      x_id_reg := xm.f_create_new_id_reg(0, cx.entity_person(), TRUE);

      INSERT INTO xm.h_person 
      (id_status,   id_unit, id_pos, id_staff, id_gen, id_country, id_nat, id_resp, id_reg, flag_sa, d_birth, f_login, f_pwd_hash, f_salt_hash)

      VALUES
      (x_id_status, 0, 0, 0, 0, 0, 0, 0, x_id_reg, TRUE,  '19010101'::DATE, x_built_in_login,   '?', '?');
      
    END IF;

    v_salt_hash     := fx.not_null(v_salt_hash);
    v_password_hash := fx.not_null(v_password_hash);
    
    -------------------------------------------------------------------------------------------------------------------
    IF LENGTH(v_salt_hash) < 10 THEN
       RAISE EXCEPTION 'The length of the "salt" for hash should not be less than 10 characters' USING HINT = 'Incorrect value for the "salt" of the hash';
    END IF;
    -------------------------------------------------------------------------------------------------------------------
    IF LENGTH(v_password_hash) < 512 THEN
       RAISE EXCEPTION 'The length of the password hash should not be less than 512 characters';
    END IF;
    -------------------------------------------------------------------------------------------------------------------
    IF LENGTH(v_person_sn) < 1 THEN v_person_sn := '?'; END IF;
    -------------------------------------------------------------------------------------------------------------------
    IF LENGTH(v_person_fn) < 1 THEN v_person_fn := '?'; END IF;
    -------------------------------------------------------------------------------------------------------------------
    IF LENGTH(v_person_pn) < 1 THEN v_person_pn := '';  END IF;
    -------------------------------------------------------------------------------------------------------------------
 
 
    IF EXISTS(SELECT * FROM xm.h_person WHERE f_login = x_built_in_login) THEN
    
        SELECT id_person INTO x_id_user FROM xm.h_person WHERE f_login = x_built_in_login;
           
        IF v_person_sn = '?' AND v_person_fn = '?' AND v_person_pn = x_empty THEN
           ---- SELECT person_pn INTO v_person_pn FROM xm.h_person WHERE id_person = x_id_user;
        END IF;    
        
    		UPDATE xm.h_person
    		SET 
    			f_pwd_hash        = v_password_hash,
    			f_salt_hash	      = v_salt_hash,
    			id_status	        = x_id_status,
    			flag_sa           = TRUE
    		WHERE id_person     = x_id_user;


        IF NOT EXISTS(select * from xm.h_person_txt where id_person = x_id_user) then
           ---- Если имя админа вообще не указано в таблице имён, то вставим предложенное пользователем имя на всех языках одно и то же ----
           INSERT INTO xm.h_person_txt (id_person, id_lang, person_sn, person_fn, person_pn, f_note) 
           SELECT x_id_user, id_object, v_person_sn, v_person_fn, v_person_pn, x_empty FROM xm.rs_lang(false); 
                                                                                                       
        end if;
        
              
        IF NOT EXISTS(select * from xm.h_person_txt where id_person = x_id_user and person_sn like v_person_sn and person_fn like v_person_fn and person_pn like v_person_pn) then
          UPDATE xm.h_person_txt /* Обновим данные админа на всех языках */
          SET 
            person_sn     = v_person_sn,
            person_fn	    = v_person_fn,
            person_pn	    = v_person_pn
          WHERE id_person = x_id_user;
    		end if;
                                                                            
    ELSE
      
        INSERT INTO xm.h_person 
        (
        id_status, id_unit, id_pos, id_staff, id_gen, id_country, id_nat, id_resp, id_reg, flag_sa, d_birth,          f_login,           f_pwd_hash,       f_salt_hash
        )
        VALUES
        (
        0,         0,       0,      0,        0,      0,          0,      0,        0,     TRUE,    '19010101'::DATE, x_built_in_login,   v_password_hash, v_salt_hash
        )

        RETURNING id_person into x_id_user;       
        
        INSERT INTO xm.h_person_txt (id_person, id_lang,     person_sn,   person_fn,   person_pn,   f_note) 
        SELECT                       x_id_user, a.id_object, v_person_sn, v_person_fn, v_person_pn, x_empty 
        FROM xm.rs_lang() a;                                         
      
    END IF;
        
    

    SELECT id_object into x_id_role_admin from xc.c_role WHERE id_object = fn.sys_id_role_admin();

    IF x_id_role_admin IS NULL THEN
      o_error := 60051;
      x_note  := x_built_in_login;
      x_msg   := 'Failed to find the identifier for the system role "Administrator"';
      x_com   := 'Table "xc.c_role" does not contain all necessary data';
      o_res   := xm.f_return_code(o_error, 0, 0, x_msg, x_note, x_req, x_pak, x_com);
    RETURN; END IF;
   

    DELETE from xm.k_role_person WHERE id_person = x_id_user;
		INSERT INTO 
		xm.k_role_person ( id_person,    id_role         ) 
		VALUES           ( x_id_user,    x_id_role_admin );


  /*   
      IF NOT EXISTS ( SELECT * from xm.j_role_user WHERE id_user = x_id_user AND id_role = x_id_role_admin ) THEN

        INSERT INTO xm.j_role_user (id_user, id_role) VALUES ( x_id_user, x_id_role_admin );

      END IF;
  */
    

    o_error := 0;
    x_note  := x_built_in_login;
    x_msg   := 'Built-in administrator account has been updated';
    o_res   := xm.f_return_code(o_error, 0, 0, x_msg, x_note, x_req, x_pak, x_com);

/* =================================================================================================================================================== */

EXCEPTION  WHEN OTHERS THEN GET STACKED DIAGNOSTICS  x_msg = MESSAGE_TEXT, x_state = RETURNED_SQLSTATE, x_e1 = PG_EXCEPTION_HINT, x_e2 = PG_EXCEPTION_DETAIL,  x_e3 = PG_EXCEPTION_CONTEXT,  x_t1 = SCHEMA_NAME, x_t2 = TABLE_NAME, x_t3 = COLUMN_NAME, x_t4 = PG_DATATYPE_NAME, x_t5 = CONSTRAINT_NAME; x_exc   = x_e3 || ' ' || TRIM( REPLACE ( x_e1 || '; ' || x_e2, '; ;', '') ); x_table = TRIM( REPLACE ( x_t1 || '; ' || x_t2 || '; ' || x_t3 || '; ' || x_t4 || '; ' || x_t5, '; ;', '') );

o_error := xm.f_get_id_msg ( x_msg, 60015, true );

CALL xm.p_event
(
    v_id_person => x_id_user,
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
    v_code_request => x_empty,

    v_request      => x_req,
    v_module       => x_proc,

    v_state        => x_state,
    v_exc          => x_exc,
    v_table        => x_table,
    v_id_event     => x_id_event
);

o_res := xm.f_return_code(o_error, x_id_user, x_id_event, x_msg, x_exc, x_empty, x_pak, x_com);

END;
$$;