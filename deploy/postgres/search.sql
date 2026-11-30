-- Bind $1 as the query vector and $2 as the page limit.
-- The caller must set the verified tenant and user with SET LOCAL or set_config(..., true).
SELECT embedding.image_id,
       embedding.embedding OPERATOR(public.<=>) $1::public.vector AS cosine_distance,
       owner_state.visibility_revision
FROM clicks.image_embeddings AS embedding
JOIN clicks.owner_index_state AS owner_state
  ON owner_state.tenant_id = embedding.tenant_id
 AND owner_state.user_id = embedding.user_id
 AND owner_state.model_id = embedding.model_id
WHERE EXISTS (
    SELECT 1
    FROM clicks.image_locations AS location
    JOIN clicks.sources AS source
      ON source.tenant_id = location.tenant_id
     AND source.user_id = location.user_id
     AND source.id = location.source_id
    WHERE location.tenant_id = embedding.tenant_id
      AND location.user_id = embedding.user_id
      AND location.image_id = embedding.image_id
      AND location.active
      AND source.active
)
ORDER BY cosine_distance, embedding.image_id
LIMIT $2;
