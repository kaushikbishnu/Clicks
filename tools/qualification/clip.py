"""Local CPU qualification for one pinned CLIP export and synthetic fixtures."""

import argparse
import hashlib
import json
import time
from pathlib import Path

import numpy as np
import onnxruntime as ort
from PIL import Image, ImageDraw, ImageOps
from tokenizers import Tokenizer

HASHES = {
    "text_model.onnx": "3f6571f5bad13a97c469c1622e1cfc4d9aef78b79fdbfcff804ca357bfada8cc",
    "vision_model.onnx": "fd6e1402a588279d1723c7534d4bcba5bc0b14b47dfab0e46f8c47b8270d7d40",
    "preprocessor_config.json": "6f638fb9401a6d6296feff533ee7efe657b787c49f954f82f5906b36ef2a1b1f",
    "tokenizer.json": "f7f3b7af117d467b58374797691a6438d3e6b9e9cef800dfd5dced7f697a90cd",
}


def verify_artifacts(directory):
    for name, expected_hash in HASHES.items():
        with (directory / name).open("rb") as artifact:
            actual_hash = hashlib.file_digest(artifact, "sha256").hexdigest()
        if actual_hash != expected_hash:
            raise ValueError(f"SHA-256 mismatch for {name}")


def unit_vectors(vectors, count):
    if vectors.shape != (count, 512) or not np.isfinite(vectors).all():
        raise ValueError(f"Invalid CLIP embedding batch with shape {vectors.shape}")
    norms = np.linalg.norm(vectors, axis=1, keepdims=True)
    if not np.isfinite(norms).all() or (norms <= 0).any():
        raise ValueError("Embedding norms must be positive and finite")
    return vectors / norms


def make_fixtures():
    fixtures = []
    for label, background in [
        ("red circle", "white"),
        ("green triangle", "white"),
        ("blue square", "white"),
    ]:
        image = Image.new("RGB", (320, 256), background)
        draw = ImageDraw.Draw(image)
        if label == "red circle":
            draw.ellipse((70, 38, 250, 218), fill="red")
        elif label == "green triangle":
            draw.polygon([(160, 33), (67, 215), (253, 215)], fill="green")
        else:
            draw.rectangle((73, 41, 247, 215), fill="blue")
        fixtures.append((label, image))
    return fixtures


def preprocess(image, config):
    image = ImageOps.exif_transpose(image).convert("RGB")
    target = config["size"]["shortest_edge"]
    width, height = image.size
    resized = image.resize(
        (width * target // min(width, height), height * target // min(width, height)),
        Image.Resampling.BICUBIC,
    )
    left = (resized.width - target) // 2
    top = (resized.height - target) // 2
    cropped = resized.crop((left, top, left + target, top + target))
    rgb = np.asarray(cropped, dtype=np.float32) * np.float32(config["rescale_factor"])
    mean = np.asarray(config["image_mean"], dtype=np.float32)
    std = np.asarray(config["image_std"], dtype=np.float32)
    return ((rgb - mean) / std).transpose(2, 0, 1)


def load_session(path):
    options = ort.SessionOptions()
    options.intra_op_num_threads = 2
    options.inter_op_num_threads = 1
    return ort.InferenceSession(str(path), sess_options=options, providers=["CPUExecutionProvider"])



def load_tokenizer(path):
    tokenizer = Tokenizer.from_file(str(path))
    tokenizer.no_padding()
    tokenizer.no_truncation()
    if (
        tokenizer.token_to_id("<|startoftext|>"),
        tokenizer.token_to_id("<|endoftext|>"),
    ) != (49406, 49407):
        raise ValueError("Unexpected CLIP special tokens")
    return tokenizer


def embed_text(query, tokenizer, session):
    ids = tokenizer.encode(query).ids
    if not (2 <= len(ids) <= 77 and ids[0] == 49406 and ids[-1] == 49407):
        raise ValueError("Invalid CLIP token sequence")
    return unit_vectors(
        session.run(["text_embeds"], {"input_ids": np.asarray([ids], dtype=np.int64)})[0], 1
    )[0]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("model_directory", type=Path)
    args = parser.parse_args()
    directory = args.model_directory
    verify_artifacts(directory)

    config = json.loads((directory / "preprocessor_config.json").read_text())
    tokenizer = load_tokenizer(directory / "tokenizer.json")

    fixtures = make_fixtures()
    started = time.perf_counter()
    vision = load_session(directory / "vision_model.onnx")
    text = load_session(directory / "text_model.onnx")
    print(f"CPU session load: {time.perf_counter() - started:.2f} s")

    pixels = np.stack([preprocess(image, config) for _, image in fixtures])
    image_vectors = unit_vectors(
        vision.run(["image_embeds"], {"pixel_values": pixels})[0], len(fixtures)
    )
    matches = 0
    for index, (label, _) in enumerate(fixtures):
        query = embed_text(f"a picture of a {label} on a white background", tokenizer, text)
        scores = image_vectors @ query
        best = int(np.argmax(scores))
        matches += best == index
        ranking = ", ".join(
            f"{fixtures[i][0]} {scores[i]:.4f}" for i in np.argsort(-scores)
        )
        print(f"{label}: {ranking}")
    print(f"Synthetic top-1 accuracy: {matches}/{len(fixtures)}")
    if matches != len(fixtures):
        raise ValueError("Paired CLIP encoders failed the synthetic matching smoke test")


if __name__ == "__main__":
    main()
