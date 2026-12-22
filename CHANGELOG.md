# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-12-22

### Added

- `Foley::Take`: a sample rate and a seeded stream of random numbers, so that the same sounds, rendered in the same order, give the same samples.
- `Foley::Clip`: recorded samples that you can fade, scale, normalize, and mix with other clips.
- `Foley::Track`: a mono or stereo mix, with a `Foley::Fader` for each sound's gain and equal-power pan.
- `Foley::Wave`: 16-bit WAVE files, scaled to a peak in decibels if you ask.
- `Foley::Tone`: a sine, triangle, square, or noise that glides between two frequencies.
- A band's instruments: `Foley::Kick`, `Foley::Hit` (a snare drum or a key's click), `Foley::Hat`, `Foley::Crash`, `Foley::Bass`, `Foley::Pluck`, `Foley::Pad`, and `Foley::Bell`, with `Foley::Partial` for overtones and `Foley.hertz` for a MIDI note's frequency.
- Instruments for impacts and movement: `Foley::Burst`, `Foley::Puff`, `Foley::Slide`, `Foley::Swish`, and `Foley::Scrape`, made of filtered noise, and `Foley::Thump` and `Foley::Metal`, made of sines.
- `Foley::Filter`: the lowpass, highpass, and bandpass filters of Robert Bristow-Johnson's Audio EQ Cookbook.
- `Foley::Room`: a stereo reverb.
- `Foley::Master` and `Foley::Clip#mastered`: a fade in, a fade out, and a soft clip for a finished mix.

[Unreleased]: https://github.com/setdef/Foley/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/setdef/Foley/releases/tag/v0.1.0
