---
name: assetview
description: How to show me sounds, images and animations and get my verdict or my pick in the terminal with the assetview CLI (~/development/assetview). Load whenever you made, changed or picked a sound, I ask for variations or options of an asset, want me to compare takes, time a sound to an animation, or I ask to hear or review assets.
---

# Assetview

I judge every asset. You can't hear, so never call a sound good because it measures well. Never hand me a path to open.

- **Different assets, is each one good?** `assetview review --title "<what I'm judging>" [--before <previous round>] <files or folders>` prints per asset `keep`, `change` with my note, `drop`, or `null` when I skipped it.
- **Variations of one asset, which is best?** `assetview pick --title "<what I'm choosing>" a.png --as "<idea>" b.png --as "<idea>" ...` takes 2 to 8 files, all sounds or all images, and labels them A, B, C in that order. It prints `picks` (one or several, each with `label` and `file`), `none` and my `note`, such as "B, but with A's roof".
- Both open a tmux pane on the right and **wait for me**, so run them in the background and pick up the answer when they exit. One at a time. Exit 1 means discarded, 2 an error.

## Variations

- Make 3 to 5 that differ in idea, not just in seed, and say in `--as` what sets each apart in a few words.
- No picks, `none` false and no note means I didn't decide: ask, don't guess.
- Next round: vary only my pick following my note, and put that pick first as A, so new ideas compare against the best so far.
- Keep the files of earlier rounds until I'm done.

## Details

- **Takes:** `review` groups `hit_1.wav`, `hit_2.wav` as takes of one sound that ship together. Keep names the same between rounds, so `--before` matches them.
- **Sound with animation:** `--clip attack.gif --at 3` plays the GIF with every sound, which starts on frame 3. I can move that frame; the one I leave it on comes back as `at`.
- **Images:** png and gif at their own size; it enlarges them by whole numbers, and all variants of a pick by the same one. Pass `--max-scale 1` for what is already enlarged, such as a screenshot. `"shrunk": true` in the answer means an image didn't fit the pane and blurred: crop it and ask again if the pixels matter.
- **Browsing:** `assetview <folder>` is for me to run; it returns no answer.
- Test your own runs with `--volume 0` in a separate tmux server, so nothing plays while I work.
