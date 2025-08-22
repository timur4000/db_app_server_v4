CREATE TABLE wms.mvc (
    id_mov bigint NOT NULL,
    id_batch integer DEFAULT 0 NOT NULL,
    id_type integer DEFAULT 0 NOT NULL
);
 
ALTER TABLE ONLY wms.mvc
    ADD CONSTRAINT mvc_pkey PRIMARY KEY (id_mov);
 
CREATE INDEX index_table_mvc_id_batch ON wms.mvc USING btree (id_batch);
 
CREATE INDEX index_table_mvc_id_type ON wms.mvc USING btree (id_type);
 
ALTER TABLE ONLY wms.mvc
    ADD CONSTRAINT mvc_id_batch_fkey FOREIGN KEY (id_batch) REFERENCES wms.w_batch(id_batch);
 
ALTER TABLE ONLY wms.mvc
    ADD CONSTRAINT mvc_id_mov_fkey FOREIGN KEY (id_mov) REFERENCES wms.mv_main(id_mov) ON DELETE CASCADE;
 
ALTER TABLE ONLY wms.mvc
    ADD CONSTRAINT mvc_id_type_fkey FOREIGN KEY (id_type) REFERENCES xc.c_type_consumption(id_object) ON UPDATE CASCADE;