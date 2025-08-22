CREATE FUNCTION wms.rs_mvcx_v2(vi_lang integer, vi_mov bigint DEFAULT 0) RETURNS SETOF wms.v_mvcx_v2
    LANGUAGE plpgsql
    AS $$ 
BEGIN 

/*
 Детали документа "Расходование" с указанием  
 1. партии и контракта по которому предмет поступил на склад     ( а также партнёр и производитель )
 2. партии и контракта по которому предмет расходуется со склада ( а также партнёр                 )
*/

  RETURN QUERY SELECT 

    a.*, 
    
    b."IdBatch",    
    b."CodeBatch",  
    b."NameBatch",  
    b."DateBatch",  
    b."IdContract",  
    b."CodeContract",  
    b."NameContract",
    b."CodeAgent",  
    b."NameAgent",  
    b."CodeMan",    
    b."NameMan",
    
    c."IdBatch2",   
    c."CodeBatch2", 
    c."NameBatch2", 
    c."DateBatch2", 
    c."IdContract2", 
    c."CodeContract2", 
    c."NameContract2",  
    c."CodeAgent2", 
    c."NameAgent2"
    
    FROM            wms.rs_mvcx_v1        ( vi_lang, vi_mov )    a 
        INNER JOIN  wms.rs_item_batch_in  ( vi_lang )            b   ON a."IdItem"     = b."IdItem"
        INNER JOIN  wms.rs_item_batch_out ( vi_lang )            c   ON a."IdItem"     = c."IdItem"

    ORDER BY a."Rank";

END $$;