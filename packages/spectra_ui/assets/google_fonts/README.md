# Bundled fonts

google_fonts fetches font files over the network by default. That makes
tests non-deterministic and breaks offline builds, so the exact weights the
design system uses are vendored here and resolved locally
(`GoogleFonts.config.allowRuntimeFetching = false` in
`test/flutter_test_config.dart`). google_fonts matches bundled assets to a
requested weight by filename, so the names on disk must stay exactly as
below.

## Files

- `Geist-Regular.ttf`, `Geist-Medium.ttf`, `Geist-SemiBold.ttf` (weights 400,
  500 and 600). Geist is the sans face.
- `GeistMono-Regular.ttf` (weight 400). Geist Mono is the monospaced face.

No other weight is bundled. Requesting one (for example 700) makes
google_fonts throw, because runtime fetching is off. The design uses nothing
above 600.

## License

Both are licensed under the SIL Open Font License, Version 1.1. The upstream
licence text is copied alongside the fonts:

- `Geist-OFL.txt`
- `GeistMono-OFL.txt`
