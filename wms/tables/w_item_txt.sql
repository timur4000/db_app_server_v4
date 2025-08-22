CREATE TABLE wms.w_item_txt (
    id_item bigint NOT NULL,
    id_lang integer NOT NULL,
    f_name text DEFAULT ''::text NOT NULL,
    f_note text DEFAULT ''::text NOT NULL
);
 
ALTER TABLE ONLY wms.w_item_txt
    ADD CONSTRAINT uk_ml_item_txt UNIQUE (id_item, id_lang);
 
CREATE INDEX index_wms_item_txt_lang ON wms.w_item_txt USING btree (id_lang);
 
CREATE INDEX index_wms_item_txt_name ON wms.w_item_txt USING btree (f_name);
 
CREATE INDEX index_wms_item_txt_note ON wms.w_item_txt USING btree (f_note);
 
ALTER TABLE ONLY wms.w_item_txt
    ADD CONSTRAINT w_item_txt_id_item_fkey FOREIGN KEY (id_item) REFERENCES wms.w_item(id_item) ON DELETE CASCADE;
 
ALTER TABLE ONLY wms.w_item_txt
    ADD CONSTRAINT w_item_txt_id_lang_fkey FOREIGN KEY (id_lang) REFERENCES xm.a_lang(id_object) ON UPDATE CASCADE ON DELETE CASCADE;