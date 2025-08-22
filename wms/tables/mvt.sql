CREATE TABLE wms.mvt (
    id_mov bigint NOT NULL,
    id_dest integer NOT NULL,
    CONSTRAINT mvt_id_dest_check CHECK ((id_dest > 0))
);
 
ALTER TABLE ONLY wms.mvt
    ADD CONSTRAINT mvt_pkey PRIMARY KEY (id_mov);
 
CREATE INDEX index_table_mvt_id_dest ON wms.mvt USING btree (id_dest);
 
ALTER TABLE ONLY wms.mvt
    ADD CONSTRAINT mvt_id_dest_fkey FOREIGN KEY (id_dest) REFERENCES xc.c_location(id_object) ON UPDATE CASCADE;
 
ALTER TABLE ONLY wms.mvt
    ADD CONSTRAINT mvt_id_mov_fkey FOREIGN KEY (id_mov) REFERENCES wms.mv_main(id_mov) ON DELETE CASCADE;