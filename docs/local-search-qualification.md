# Local search dependency qualification

On 30 November 2026 the local CPU checks passed on Debian 13 x86-64 with PostgreSQL 17.12, pgvector 0.8.0, Python 3.12 and ONNX Runtime 1.24.4. This evidence covers the B02 and B03 qualification spikes and part of AC-06 and AC-09.

## PostgreSQL and pgvector

Run the SQL as an administrator of an isolated disposable database with pgvector available. The script creates temporary qualification objects inside a transaction and rolls them back.

```sh
psql -X --dbname "$CLICKS_QUALIFICATION_DATABASE" -f tools/qualification/pgvector.sql
```

The check uses forced row-level security and distinct non-owner reader and writer roles. It verified that missing scope returns no rows, exact cosine ordering uses image ID to break ties, another tenant and user stay invisible even when their vectors match better, a retired model is excluded, and writes across owner scopes fail. After rolling back a savepoint, a second scope on the same connection saw only its own rows. The SQL fixture uses three-dimensional synthetic vectors to exercise the database behavior. Application migrations, Npgsql pooling checks and HTTP authorization remain release work.

## CLIP candidate

The tested candidate is the [Xenova CLIP ViT-B/32 ONNX export](https://huggingface.co/Xenova/clip-vit-base-patch32/tree/6b7c523703ae26e39be4b03774966f8571c7f523), published with MIT metadata and derived from [OpenAI CLIP](https://github.com/openai/CLIP). The smoke check verifies SHA-256 for both encoders, the tokenizer and image preprocessing configuration. The full-precision graphs total about 606 MB and are loaded from a directory outside the repository.

```sh
python3 -m venv /tmp/clicks-qualification-venv
/tmp/clicks-qualification-venv/bin/pip install -r tools/qualification/requirements.txt
model_dir="$(mktemp -d)"
revision=6b7c523703ae26e39be4b03774966f8571c7f523
for artifact in tokenizer.json preprocessor_config.json onnx/text_model.onnx onnx/vision_model.onnx; do
    curl --fail --location --silent --show-error \
      "https://huggingface.co/Xenova/clip-vit-base-patch32/resolve/$revision/$artifact?download=true" \
      --output "$model_dir/${artifact##*/}" || exit 1
done
/tmp/clicks-qualification-venv/bin/python tools/qualification/clip.py "$model_dir"
```

The vision graph accepts float32 RGB NCHW input and returns 512 values per image. The text graph accepts int64 token IDs and returns 512 values per query. The check verifies CLIP special tokens and the 77-token context limit for its prompts, rejects invalid embeddings, and normalises output vectors before cosine scoring.

| Synthetic text query | Top result | Cosine similarity | Margin to second |
| --- | --- | ---: | ---: |
| Red circle on a white background | Red circle | 0.3127 | 0.0553 |
| Green triangle on a white background | Green triangle | 0.3701 | 0.1047 |
| Blue square on a white background | Blue square | 0.3358 | 0.0802 |

The paired CPU sessions loaded in 1.09 seconds in this run. The smoke check uses synthetic shapes and the Python runtime. Production qualification still needs upstream reference parity, .NET ONNX Runtime validation, measured memory and cold start in the target container, model provenance and licence review, and search quality measured on a licensed photo set.

## Local photo ingestion and search

For a small read-only sample, use the same Python environment and verified model artifacts above. Use a disposable PostgreSQL database with the `vector` extension already enabled. The tool scans up to eight JPEG or PNG files by default, generates numbered thumbnails in a new local directory, and checks that a second ingestion pass adds no duplicate rows. Queries return the top three thumbnail names and cosine scores. The index exists only for the database session.

```sh
export CLICKS_QUALIFICATION_DATABASE='host=127.0.0.1 port=5432 dbname=clicks_test user=clicks_test'
/tmp/clicks-qualification-venv/bin/python tools/qualification/photo_search.py \
  "$model_dir" /path/to/sample-images /path/to/new-thumbnails \
  --query "a dog on a beach"
```

Use a trusted sample directory and keep any private originals and generated thumbnails outside Git. The test exercises the local inference and persistence path independently of the .NET HTTP API.
