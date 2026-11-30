\set ON_ERROR_STOP on

-- Run as an administrator of a disposable PostgreSQL database.
BEGIN;
CREATE EXTENSION IF NOT EXISTS vector WITH SCHEMA public;
CREATE ROLE clicks_qualification_reader NOLOGIN NOBYPASSRLS;
CREATE ROLE clicks_qualification_writer NOLOGIN NOBYPASSRLS;
CREATE SCHEMA clicks_qualification;

CREATE TABLE clicks_qualification.embeddings (
  tenant_id uuid NOT NULL,
  user_id uuid NOT NULL,
  image_id uuid NOT NULL,
  model_version text NOT NULL,
  embedding public.vector(3) NOT NULL,
  PRIMARY KEY (tenant_id, user_id, image_id, model_version)
);

ALTER TABLE clicks_qualification.embeddings ENABLE ROW LEVEL SECURITY;
ALTER TABLE clicks_qualification.embeddings FORCE ROW LEVEL SECURITY;
CREATE POLICY owner_scope ON clicks_qualification.embeddings
USING (
  tenant_id = NULLIF(current_setting('clicks.tenant_id', true), '')::uuid
  AND user_id = NULLIF(current_setting('clicks.user_id', true), '')::uuid
)
WITH CHECK (
  tenant_id = NULLIF(current_setting('clicks.tenant_id', true), '')::uuid
  AND user_id = NULLIF(current_setting('clicks.user_id', true), '')::uuid
);

GRANT USAGE ON SCHEMA clicks_qualification TO clicks_qualification_reader, clicks_qualification_writer;
GRANT SELECT ON clicks_qualification.embeddings TO clicks_qualification_reader, clicks_qualification_writer;
GRANT INSERT ON clicks_qualification.embeddings TO clicks_qualification_writer;

INSERT INTO clicks_qualification.embeddings VALUES
  ('10000000-0000-0000-0000-000000000001', '20000000-0000-0000-0000-000000000001', '30000000-0000-0000-0000-000000000001', 'active', '[0.8,0.6,0]'),
  ('10000000-0000-0000-0000-000000000001', '20000000-0000-0000-0000-000000000001', '30000000-0000-0000-0000-000000000002', 'active', '[0.8,0.6,0]'),
  ('10000000-0000-0000-0000-000000000001', '20000000-0000-0000-0000-000000000001', '30000000-0000-0000-0000-000000000003', 'retired', '[1,0,0]'),
  ('10000000-0000-0000-0000-000000000001', '20000000-0000-0000-0000-000000000002', '30000000-0000-0000-0000-000000000001', 'active', '[1,0,0]'),
  ('10000000-0000-0000-0000-000000000002', '20000000-0000-0000-0000-000000000001', '30000000-0000-0000-0000-000000000004', 'active', '[1,0,0]');

SET ROLE clicks_qualification_reader;
DO $$
BEGIN
  IF EXISTS (SELECT FROM clicks_qualification.embeddings) THEN
    RAISE EXCEPTION 'Missing scope exposed rows';
  END IF;
END $$;

SAVEPOINT owner_a;
SELECT set_config('clicks.tenant_id', '10000000-0000-0000-0000-000000000001', true);
SELECT set_config('clicks.user_id', '20000000-0000-0000-0000-000000000001', true);
DO $$
DECLARE
  results uuid[];
BEGIN
  SELECT array_agg(image_id ORDER BY embedding OPERATOR(public.<=>) '[1,0,0]'::public.vector, image_id)
  INTO results
  FROM clicks_qualification.embeddings WHERE model_version = 'active';
  IF results IS DISTINCT FROM ARRAY[
    '30000000-0000-0000-0000-000000000001'::uuid,
    '30000000-0000-0000-0000-000000000002'::uuid
  ] THEN
    RAISE EXCEPTION 'Ranking, tie ordering, model filtering or owner isolation failed: %', results;
  END IF;
  IF has_table_privilege(current_user, 'clicks_qualification.embeddings', 'INSERT') THEN
    RAISE EXCEPTION 'Read role can insert embeddings';
  END IF;
END $$;
ROLLBACK TO SAVEPOINT owner_a;

DO $$
BEGIN
  IF EXISTS (SELECT FROM clicks_qualification.embeddings) THEN
    RAISE EXCEPTION 'Reused connection retained the previous scope';
  END IF;
END $$;

SELECT set_config('clicks.tenant_id', '10000000-0000-0000-0000-000000000001', true);
SELECT set_config('clicks.user_id', '20000000-0000-0000-0000-000000000002', true);
SET ROLE clicks_qualification_writer;
DO $$
DECLARE
  visible uuid[];
BEGIN
  SELECT array_agg(user_id) INTO visible FROM clicks_qualification.embeddings;
  IF visible IS DISTINCT FROM ARRAY['20000000-0000-0000-0000-000000000002'::uuid] THEN
    RAISE EXCEPTION 'Second owner received another scope: %', visible;
  END IF;

  INSERT INTO clicks_qualification.embeddings VALUES (
    '10000000-0000-0000-0000-000000000001', '20000000-0000-0000-0000-000000000002',
    '30000000-0000-0000-0000-000000000005', 'active', '[0,1,0]'
  );
  BEGIN
    INSERT INTO clicks_qualification.embeddings VALUES (
      '10000000-0000-0000-0000-000000000001', '20000000-0000-0000-0000-000000000001',
      '30000000-0000-0000-0000-000000000006', 'active', '[0,1,0]'
    );
    RAISE EXCEPTION 'Write role inserted an embedding into a different owner scope';
  EXCEPTION WHEN insufficient_privilege THEN
    NULL;
  END;
END $$;

RESET ROLE;
SELECT current_setting('server_version') AS postgres, extversion AS pgvector
FROM pg_extension WHERE extname = 'vector';
ROLLBACK;
\echo PostgreSQL qualification passed
