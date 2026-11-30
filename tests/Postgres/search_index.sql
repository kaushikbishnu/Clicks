\set ON_ERROR_STOP on
\ir ../../deploy/postgres/migrations/001_search_index.sql
BEGIN;

INSERT INTO clicks.model_versions (id, manifest, dimensions) VALUES
    ('active', '{}', 512), ('retired', '{}', 512);

INSERT INTO clicks.owner_index_state (tenant_id, user_id, model_id)
SELECT '10000000-0000-0000-0000-000000000001', candidate, 'active'
FROM unnest(ARRAY[
    '20000000-0000-0000-0000-000000000001'::uuid,
    '20000000-0000-0000-0000-000000000002'::uuid
]) AS candidate;

INSERT INTO clicks.sources
SELECT tenant_id, user_id, '30000000-0000-0000-0000-000000000001', true
FROM clicks.owner_index_state;

INSERT INTO clicks.images
SELECT tenant_id, user_id, id, decode(lpad(n::text, 64, '0'), 'hex')
FROM clicks.owner_index_state
CROSS JOIN (VALUES
    (1, '40000000-0000-0000-0000-000000000001'::uuid),
    (2, '40000000-0000-0000-0000-000000000002'::uuid)
) AS fixture(n, id);

INSERT INTO clicks.image_locations
SELECT tenant_id, user_id, '30000000-0000-0000-0000-000000000001', id::text, id,
       id = '40000000-0000-0000-0000-000000000001'
FROM clicks.images;

INSERT INTO clicks.image_embeddings
SELECT tenant_id, user_id, id, 'active', ('[1' || repeat(',0', 511) || ']')::vector
FROM clicks.images;

INSERT INTO clicks.image_embeddings
SELECT tenant_id, user_id, id, 'retired', ('[1' || repeat(',0', 511) || ']')::vector
FROM clicks.images
WHERE id = '40000000-0000-0000-0000-000000000001';

SET ROLE clicks_api_runtime;
\set search_query `sed '$s/;$//' deploy/postgres/search.sql`
PREPARE clicks_test_search(vector, integer) AS :search_query;

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM clicks.image_embeddings) THEN
        RAISE EXCEPTION 'No-scope query exposed embeddings';
    END IF;
END $$;

SELECT set_config('clicks.tenant_id', '10000000-0000-0000-0000-000000000001', true);
SELECT set_config('clicks.user_id', '20000000-0000-0000-0000-000000000001', true);
DO $$
DECLARE
    count_rows integer := 0;
    matched record;
    query_vector vector := ('[1' || repeat(',0', 511) || ']')::vector;
BEGIN
    FOR matched IN EXECUTE format('EXECUTE clicks_test_search(%L, 10)', query_vector)
    LOOP
        count_rows := count_rows + 1;
        IF matched.image_id <> '40000000-0000-0000-0000-000000000001' OR matched.cosine_distance <> 0 THEN
            RAISE EXCEPTION 'Wrong or invisible result returned: %', matched;
        END IF;
    END LOOP;
    IF count_rows <> 1 THEN
        RAISE EXCEPTION 'Expected one owner-scoped active result, got %', count_rows;
    END IF;

    IF has_table_privilege(current_user, 'clicks.image_embeddings', 'INSERT') THEN
        RAISE EXCEPTION 'API can write embeddings';
    END IF;
END $$;

SET ROLE clicks_worker_runtime;
DO $$
BEGIN
    BEGIN
        INSERT INTO clicks.images VALUES (
            '10000000-0000-0000-0000-000000000001', '20000000-0000-0000-0000-000000000002',
            '40000000-0000-0000-0000-000000000003', decode(repeat('ab', 32), 'hex')
        );
        RAISE EXCEPTION 'Worker could insert into another owner';
    EXCEPTION WHEN insufficient_privilege THEN
        NULL;
    END;
END $$;

ROLLBACK;
\echo PostgreSQL search migration checks passed
