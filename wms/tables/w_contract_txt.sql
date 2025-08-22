CREATE TABLE wms.w_contract_txt (
    id_contract integer NOT NULL,
    id_lang integer NOT NULL,
    f_name text DEFAULT ''::text NOT NULL,
    f_note text DEFAULT ''::text NOT NULL
);
 
ALTER TABLE ONLY wms.w_contract_txt
    ADD CONSTRAINT pk_contract_name PRIMARY KEY (id_contract, id_lang);
 
CREATE INDEX index_table_w_contract_id_language ON wms.w_contract_txt USING btree (id_lang);
 
CREATE INDEX index_table_w_contract_name_object ON wms.w_contract_txt USING btree (f_name);
 
CREATE INDEX index_table_w_contract_note_object ON wms.w_contract_txt USING btree (f_note);
 
ALTER TABLE ONLY wms.w_contract_txt
    ADD CONSTRAINT fk_wms_contract_txt_id_lang FOREIGN KEY (id_lang) REFERENCES xm.a_lang(id_object) ON UPDATE CASCADE ON DELETE CASCADE;
 
ALTER TABLE ONLY wms.w_contract_txt
    ADD CONSTRAINT fk_wms_contract_txt_id_object FOREIGN KEY (id_contract) REFERENCES wms.w_contract(id_contract) ON DELETE CASCADE;