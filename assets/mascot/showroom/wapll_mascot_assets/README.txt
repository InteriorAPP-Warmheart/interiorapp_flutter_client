WAPLL mascot WebP assets

- All images are individual 384 x 384 px RGBA WebP files (lossy q85; 1024px masters kept outside the app bundle) with transparent backgrounds.
- Character size and bottom alignment are normalized across frames for easier overlay animation.
- Look-around frames: 02_look_left.webp -> 03_look_front.webp -> 04_look_right.webp.
- Running loop frames: 07_run_01.webp -> 08_run_02.webp -> 09_run_03.webp -> 10_run_04.webp, then repeat.
- Seated happy loop: 05_happy_sit_loop.webp.
- Relief transition: 11_relief_sit.webp -> 12_happy_transition.webp, then use the seated happy loop if desired.

Flutter example:
Image.asset('assets/mascot/01_fall.webp', fit: BoxFit.contain)

These are extracted/raster WebP sprite assets, not a Rive or Lottie animation file. Flutter should control frame timing and the mascot overlay position.
