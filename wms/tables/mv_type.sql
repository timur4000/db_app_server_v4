CREATE TABLE wms.mv_type (
    id_object integer NOT NULL,
    f_code text NOT NULL,
    f_rank text NOT NULL,
    f_short text DEFAULT ''::text NOT NULL,
    f_name text DEFAULT ''::text NOT NULL,
    f_note text DEFAULT ''::text NOT NULL
);
 
ALTER TABLE ONLY wms.mv_type
    ADD CONSTRAINT mv_type_pkey PRIMARY KEY (id_object);