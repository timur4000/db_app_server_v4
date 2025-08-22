CREATE TABLE wms.w_batch_txt (
    id_batch integer NOT NULL,
    id_lang integer NOT NULL,
    f_name text DEFAULT ''::text NOT NULL,
    f_note text DEFAULT ''::text NOT NULL
);
 
ALTER TABLE ONLY wms.w_batch_txt
    ADD CONSTRAINT pk_batch_name PRIMARY KEY (id_batch, id_lang);
 
CREATE INDEX index_table_w_batch_id_language ON wms.w_batch_txt USING btree (id_lang);
 
CREATE INDEX index_table_w_batch_name_object ON wms.w_batch_txt USING btree (f_name);
 
CREATE INDEX index_table_w_batch_note_object ON wms.w_batch_txt USING btree (f_note);
 
ALTER TABLE ONLY wms.w_batch_txt
    ADD CONSTRAINT fk_wms_batch_txt_id_lang FOREIGN KEY (id_lang) REFERENCES xm.a_lang(id_object) ON UPDATE CASCADE ON DELETE CASCADE;
 
ALTER TABLE ONLY wms.w_batch_txt
    ADD CONSTRAINT fk_wms_batch_txt_id_object FOREIGN KEY (id_batch) REFERENCES wms.w_batch(id_batch) ON DELETE CASCADE;