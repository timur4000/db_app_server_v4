CREATE TABLE wms.w_nomen_txt (
    id_nomen integer NOT NULL,
    id_lang integer NOT NULL,
    f_name text DEFAULT ''::text NOT NULL,
    f_note text DEFAULT ''::text NOT NULL
);
 
ALTER TABLE ONLY wms.w_nomen_txt
    ADD CONSTRAINT pk_nomenclature_name PRIMARY KEY (id_nomen, id_lang);
 
CREATE INDEX index_table_w_nomen_name_object ON wms.w_nomen_txt USING btree (f_name);
 
CREATE INDEX index_table_w_nomen_note_object ON wms.w_nomen_txt USING btree (f_note);
 
ALTER TABLE ONLY wms.w_nomen_txt
    ADD CONSTRAINT fk_wms_nomenclature_txt_id_lang FOREIGN KEY (id_lang) REFERENCES xm.a_lang(id_object) ON UPDATE CASCADE ON DELETE CASCADE;
 
ALTER TABLE ONLY wms.w_nomen_txt
    ADD CONSTRAINT fk_wms_nomenclature_txt_id_object FOREIGN KEY (id_nomen) REFERENCES wms.w_nomen(id_nomen) ON DELETE CASCADE;