CREATE TABLE wms.mva (
    id_mov bigint NOT NULL,
    id_batch integer DEFAULT 0 NOT NULL
);
 
ALTER TABLE ONLY wms.mva
    ADD CONSTRAINT mva_pkey PRIMARY KEY (id_mov);
 
CREATE INDEX index_table_mva_id_batch ON wms.mva USING btree (id_batch);
 
ALTER TABLE ONLY wms.mva
    ADD CONSTRAINT mva_id_batch_fkey FOREIGN KEY (id_batch) REFERENCES wms.w_batch(id_batch);
 
ALTER TABLE ONLY wms.mva
    ADD CONSTRAINT mva_id_mov_fkey FOREIGN KEY (id_mov) REFERENCES wms.mv_main(id_mov) ON DELETE CASCADE;