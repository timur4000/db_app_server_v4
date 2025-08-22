CREATE FUNCTION fx.get_id_row_for_object_name(vi_object bigint, vi_entity integer, vx_entity text, vi_lang integer, vx_lang text) RETURNS text
    LANGUAGE plpgsql
    AS $$

BEGIN  ---- При выборке списка названий одного объекта на всех языках необходимо создать искусственный идентификатор для каждой строки ----

RETURN   'ID_OBJECT=' || vi_object::TEXT || ';ID_ENTITY=' || vi_entity::TEXT || ';CODE_ENTITY=' || vx_entity || ';ID_LANG=' || vi_lang || ';CODE_LANG=' || vx_lang || ';'; 

END;
$$;