CREATE TABLE xm.sc_access (
    id_event bigint NOT NULL,
    d_create timestamp(0) without time zone DEFAULT now() NOT NULL,
    d_refresh timestamp(0) without time zone DEFAULT now() NOT NULL,
    id_person integer NOT NULL,
    id_lang integer DEFAULT 0 NOT NULL,
    is_expired integer DEFAULT 0 NOT NULL,
    k_access text NOT NULL,
    k_refresh text NOT NULL,
    k_logout text DEFAULT ''::text NOT NULL,
    f_server text DEFAULT ''::text NOT NULL,
    f_client text DEFAULT ''::text NOT NULL,
    code_lang text DEFAULT 'eng'::text NOT NULL
);
 
ALTER TABLE xm.sc_access ALTER COLUMN id_event ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME xm.sc_access_id_event_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
 
ALTER TABLE ONLY xm.sc_access
    ADD CONSTRAINT sc_access_k_access_key UNIQUE (k_access);
 
ALTER TABLE ONLY xm.sc_access
    ADD CONSTRAINT sc_access_k_refresh_key UNIQUE (k_refresh);
 
ALTER TABLE ONLY xm.sc_access
    ADD CONSTRAINT sc_access_pkey PRIMARY KEY (id_event);
 
CREATE INDEX index_security_access_date_create ON xm.sc_access USING btree (d_create);
 
CREATE INDEX index_security_access_id_person ON xm.sc_access USING btree (id_person);
 
ALTER TABLE ONLY xm.sc_access
    ADD CONSTRAINT sc_access_id_person_fkey FOREIGN KEY (id_person) REFERENCES xm.h_person(id_person) ON DELETE CASCADE;