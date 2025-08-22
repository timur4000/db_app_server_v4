CREATE TABLE wms.mv_main_txt (
    id_mov bigint NOT NULL,
    id_lang integer NOT NULL,
    f_name text DEFAULT ''::text NOT NULL,
    f_note text DEFAULT ''::text NOT NULL
);
 
ALTER TABLE ONLY wms.mv_main_txt
    ADD CONSTRAINT uk_ml_mv_main_txt UNIQUE (id_mov, id_lang);
 
CREATE INDEX index_mv_main_txt_lang ON wms.mv_main_txt USING btree (id_lang);
 
CREATE INDEX index_mv_main_txt_name ON wms.mv_main_txt USING btree (f_name);
 
CREATE INDEX index_mv_main_txt_note ON wms.mv_main_txt USING btree (f_note);
 
ALTER TABLE ONLY wms.mv_main_txt
    ADD CONSTRAINT mv_main_txt_id_lang_fkey FOREIGN KEY (id_lang) REFERENCES xm.a_lang(id_object) ON UPDATE CASCADE ON DELETE CASCADE;
 
ALTER TABLE ONLY wms.mv_main_txt
    ADD CONSTRAINT mv_main_txt_id_mov_fkey FOREIGN KEY (id_mov) REFERENCES wms.mv_main(id_mov) ON DELETE CASCADE;