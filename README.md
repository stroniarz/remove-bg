# remove-bg

Remove background from images on macOS using the native Vision framework — the same model that Preview, Finder, and Photos use for **Remove Background**. CLI front-end. Local-only, no upload, no API.

Includes a [Claude Code skill](./SKILL.md) so Claude triggers the tool automatically when you ask it to cut out a subject, isolate a product, or "make this transparent."

## Why

You already have an excellent background-removal model on your Mac. The Vision request `VNGenerateForegroundInstanceMaskRequest` (added in macOS 14 Sonoma) is the same model that powers the right-click → **Remove Background** action in Preview and Finder. It's:

- Local — nothing leaves your machine
- Free — no API cost, no rate limits
- Fast — typical 12-megapixel photo: under a second
- Good enough — for product photography, hero crops, blog illustrations, mockups

What was missing was a CLI. So: 70 lines of Swift, one `xcrun swiftc` build, and you can pipe it into shell scripts, build pipelines, or hand it to Claude Code as a tool.

## Install

```sh
git clone https://github.com/stroniarz/remove-bg.git
cd remove-bg && ./install.sh
```

The installer:
1. Compiles `remove_bg.swift` into a `remove-bg` binary.
2. Symlinks it to `~/bin/remove-bg`.
3. If `~/.claude/skills/` exists, symlinks `SKILL.md` there too — so Claude Code recognises it as an available skill.

Add `~/bin` to your `PATH` if it isn't already.

**Requires macOS 14+.**

## Usage

```sh
remove-bg input.jpg output.png
```

- Any image format Cocoa can decode goes in (JPG, PNG, HEIC, TIFF, WEBP).
- Output is always PNG with an alpha channel.
- Exit codes: `0` ok · `1` usage error · `2` failed to load input · `3` Vision request failed.

### Batch a folder

```sh
mkdir -p out
for f in *.jpg; do remove-bg "$f" "out/${f%.jpg}.png"; done
```

iPhone HEIC:

```sh
for f in *.HEIC; do remove-bg "$f" "out/${f%.HEIC}.png"; done
```

## With Claude Code

After `./install.sh`, the skill is registered. In a Claude Code session you can say:

> Wytnij tło z `~/Desktop/produkt.jpg`.

or

> Remove the background from every image in `studio/2024-04/` and put the PNGs in `out/`.

Claude reads `SKILL.md`, plans the call, runs `remove-bg`, and reports the output paths. The skill description is multilingual — English and Polish triggers both work.

## Failure modes

- **macOS < 14:** Vision request errors out (exit 3). No workaround in this tool.
- **Empty mask:** Vision didn't find a clear foreground. Try cropping closer to the subject.
- **Multiple subjects:** All detected foreground instances are merged into one mask. To isolate one of several, use Preview's manual brush.
- **Very large images (>50 MP):** Vision can run out of memory. Downscale first: `sips -Z 4000 input.jpg --out smaller.jpg`.

## How it works

`remove_bg.swift` is ~70 lines:

1. Load the input image into a `CIImage`.
2. Run `VNGenerateForegroundInstanceMaskRequest` against it.
3. Get the mask back, composite it into the input as an alpha channel.
4. Encode the result as PNG, write to the output path.

That's the whole tool. The intelligence is the Vision model — Apple's, on your machine.

## License

MIT. See [LICENSE](./LICENSE).

---

Part of [stroniarz-tools](https://github.com/stroniarz/stroniarz-tools) — a small kit of macOS-native CLIs.
