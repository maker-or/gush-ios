# Flow

Run `python3 Scripts/WelcomeFilm/Flow/flow.py` on a Mac with Metal, Swift, FFmpeg, NumPy, SciPy and Pillow. The output is `build/Bloom/Flow/Gush-Flow.mp4`. Append `test` to produce a small contact sheet instead. No poster images or project assets are required.

- `flow.py` defines the lettering and choreographs 16 paths and a separate daisy. It rasterizes the final Baskerville caption to a single-channel mask.
- `Render.swift` sends each frame's path data to Metal.
- `Flow.metal` computes the stroke surfaces, ink, lighting, staff lines, flower notes and falling petals.
- `music.py` synthesizes the 13-second score.

The renderer is an offline Mac tool. The iOS welcome screen is unchanged.
