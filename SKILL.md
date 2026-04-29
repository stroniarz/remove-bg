---
name: remove-bg
description: Remove background from images on macOS using the native Vision framework (VNGenerateForegroundInstanceMaskRequest) — same quality as Preview/Finder "Remove Background". Triggers on phrases like "remove background", "cut out subject", "isolate product", "transparent PNG", and Polish equivalents ("wytnij tło", "usuń tło"). Output is PNG with alpha. Single image or batch over a folder. Local-only, no upload.
---

# remove-bg

CLI front-end for the macOS Vision foreground-instance-mask request. Same model that Preview, Finder, and Photos use for the "Remove Background" action. Runs locally — no upload, no API call.

## When this skill applies

User intent (English or Polish):

- "remove background", "cut out the subject", "isolate product on transparent bg"
- "make this PNG with alpha", "transparent background"
- "wytnij tło", "usuń tło", "wymaskuj produkt"
- Any task whose deliverable is a PNG with the subject preserved and the background transparent.

Do NOT use for: chroma-keying, manual masking with exclusion zones, or non-macOS environments.

## Prerequisites

The `remove-bg` binary must be on `PATH`. Verify with `which remove-bg`. If missing:

```sh
git clone https://github.com/stroniarz/remove-bg.git
cd remove-bg && ./install.sh
# ensure ~/bin is in PATH
```

Requires **macOS 14+** (the foreground-instance-mask request was added in Sonoma).

## Usage

### Single image

```sh
remove-bg input.jpg output.png
```

- Input: any format Cocoa can decode (JPG, PNG, HEIC, TIFF, WEBP).
- Output: always PNG with alpha.
- Exit codes: `0` ok, `1` usage error, `2` couldn't load input, `3` Vision request failed.

### Batch over a folder

```sh
mkdir -p out
for f in *.jpg; do remove-bg "$f" "out/${f%.jpg}.png"; done
```

For HEIC iPhone photos:

```sh
for f in *.HEIC; do remove-bg "$f" "out/${f%.HEIC}.png"; done
```

## How to apply this skill

When the user asks to remove the background from a referenced file:

1. Verify the input file exists; resolve its absolute path.
2. Determine the output path: same directory, same basename, `.png` extension, with a `-nobg` suffix if the input already ends in `.png` (avoid overwriting). Ask the user if unsure.
3. Run `remove-bg <input> <output>` via Bash.
4. Report the output path. Do not open it automatically.

For folder-level requests, build a glob loop. Match the suffix-strip pattern to the input format (`${f%.jpg}` for JPG, `${f%.HEIC}` for HEIC, etc.).

## Failure modes worth knowing

- **macOS < 14:** Vision request errors out (exit 3). Inform the user of the macOS version requirement.
- **No clear foreground subject:** Vision returns an empty mask, output is fully transparent. Suggest cropping to the subject first.
- **Multiple subjects:** Vision merges all detected instances into one mask. Isolating a single subject from several requires manual masking — out of scope here.
- **Very large images (>50 MP):** Vision may run out of memory. Suggest downscaling first (`sips -Z 4000 input.jpg --out smaller.jpg`).

## Examples

```sh
# Product photo for e-commerce
remove-bg studio/product-001.jpg out/product-001.png

# Hero illustration with PNG alpha
remove-bg ~/Downloads/IMG_4242.HEIC ~/Desktop/hero-cutout.png

# Batch: every JPG in current folder, transparent versions to ./out
mkdir -p out
for f in *.jpg; do remove-bg "$f" "out/${f%.jpg}.png"; done
```
