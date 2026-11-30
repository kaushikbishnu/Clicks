"""Exercise local JPEG/PNG ingestion and text search in a disposable pgvector database."""

import argparse
import hashlib
import json
import os
import stat
from pathlib import Path

import numpy as np
import psycopg
from PIL import Image, ImageOps

from clip import embed_text, load_session, load_tokenizer, preprocess, unit_vectors, verify_artifacts

MAX_BYTES = 12 * 1024 * 1024
MAX_PIXELS = 32_000_000
SUFFIXES = {".jpg", ".jpeg", ".png"}


def read_photo(path):
    try:
        with path.open("rb") as source:
            size = os.fstat(source.fileno()).st_size
            if not 0 < size <= MAX_BYTES:
                return None
            digest = hashlib.file_digest(source, "sha256").digest()
            source.seek(0)
            with Image.open(source, formats=("JPEG", "PNG")) as decoded:
                if decoded.width * decoded.height > MAX_PIXELS:
                    return None
                return digest, ImageOps.exif_transpose(decoded).convert("RGB")
    except (OSError, ValueError, Image.DecompressionBombError):
        return None


def vector_literal(values):
    return "[" + ",".join(str(float(value)) for value in values) + "]"


def ingest(cursor, paths, output, processor, vision):
    inserted = 0
    for path in paths:
        if not stat.S_ISREG(path.lstat().st_mode):
            continue
        result = read_photo(path)
        if result is None:
            continue
        digest, photo = result
        with photo:
            cursor.execute("SELECT 1 FROM clicks_qualification_photos WHERE digest = %s", (digest,))
            if cursor.fetchone() is not None:
                continue
            pixels = np.expand_dims(preprocess(photo, processor), 0)
            embedding = unit_vectors(vision.run(["image_embeds"], {"pixel_values": pixels})[0], 1)[0]
            cursor.execute(
                """
                INSERT INTO clicks_qualification_photos (digest, embedding)
                VALUES (%s, %s::vector) RETURNING image_id
                """,
                (digest, vector_literal(embedding)),
            )
            (image_id,) = cursor.fetchone()
            with ImageOps.contain(photo, (320, 320)) as thumbnail:
                thumbnail.info.clear()
                thumbnail.save(output / f"{image_id:02}.jpg", format="JPEG", quality=85)
            inserted += 1
    return inserted


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("model_directory", type=Path)
    parser.add_argument("images", type=Path)
    parser.add_argument("thumbnails", type=Path, help="New directory for numbered thumbnails")
    parser.add_argument("--query", required=True, action="append")
    parser.add_argument("--limit", type=int, default=8, choices=range(1, 21), metavar="1–20")
    args = parser.parse_args()
    dsn = os.environ.get("CLICKS_QUALIFICATION_DATABASE")
    if not dsn:
        parser.error("Set CLICKS_QUALIFICATION_DATABASE to a disposable database with pgvector enabled")

    paths = sorted(path for path in args.images.iterdir() if path.suffix.lower() in SUFFIXES)
    paths = paths[: args.limit]
    if not paths:
        parser.error("No JPEG or PNG files in the sample directory")
    verify_artifacts(args.model_directory)
    processor = json.loads((args.model_directory / "preprocessor_config.json").read_text())
    tokenizer = load_tokenizer(args.model_directory / "tokenizer.json")
    vision = load_session(args.model_directory / "vision_model.onnx")
    text = load_session(args.model_directory / "text_model.onnx")
    query_vectors = [embed_text(query, tokenizer, text) for query in args.query]
    args.thumbnails.mkdir(mode=0o700)

    with psycopg.connect(dsn) as connection, connection.cursor() as cursor:
        cursor.execute(
            """
            CREATE TEMP TABLE clicks_qualification_photos (
                image_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                digest bytea NOT NULL UNIQUE,
                embedding vector(512) NOT NULL
            ) ON COMMIT DROP
            """
        )
        first = ingest(cursor, paths, args.thumbnails, processor, vision)
        second = ingest(cursor, paths, args.thumbnails, processor, vision)
        if not first or second:
            raise RuntimeError(f"Expected a nonempty first pass and no duplicates, got {first}, {second}")
        print(f"First pass indexed {first} unique photos. Second pass added {second}.")
        for index, query_vector in enumerate(query_vectors, 1):
            cursor.execute(
                """
                SELECT image_id, 1 - (embedding <=> %s::vector) AS cosine
                FROM clicks_qualification_photos
                ORDER BY cosine DESC, image_id
                LIMIT 3
                """,
                (vector_literal(query_vector),),
            )
            ranking = ", ".join(f"{image_id:02}.jpg ({cosine:.4f})" for image_id, cosine in cursor.fetchall())
            print(f"Query {index}: {ranking}")


if __name__ == "__main__":
    main()
