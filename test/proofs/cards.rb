# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "digest"
require "json"
require "foley"

# A card table's sounds, as a card game's recipes make them with Foley: paper,
# felt, and the table for the cards, and struck metal and bells for its
# payoffs. Each sound has variants, each from its own seed, and each variant
# is faded, normalized to the sound's peak, and written twice: dry, in mono,
# and as a small room's answer to it, in stereo. cards.json holds the SHA-256
# of each variant's two WAVE files, the same on every platform, and of its
# mono levels as doubles, on each platform.
#
# The recipes, which layers each sound has and what each draws at random,
# belong to the game; the instruments are Foley's.
module CardsProof
  RATE = 44_100
  SOUNDS = JSON.parse(File.read(File.join(__dir__, "cards.json")))
  PEAKS = {
"tick" => 0.7,
"snap" => 0.6,
"flick" => 0.5,
"slide" => 0.55,
"swish" => 0.6,
"tap" => 0.85,
"bridge" => 0.7,
"gather" => 0.6,
"chime_low" => 0.4,
"chime_high" => 0.35,
"rise" => 0.35,
"ring" => 0.45,
"clang" => 0.8,
"clink" => 0.5,
}.freeze
  CHIME = [[1.0, 1.0], [2.0, 0.45], [2.76, 0.22], [5.4, 0.08]].map { Foley::Partial.new(*it) }
  ROOM = Foley::Room.new(feedback: 0.72, damping: 0.45, spread: 23, tail: 0.25, level: 0.16)

  # One variant's recipe, played in a take seeded as the game seeds it.
  class Recipe
    def initialize(name, variant) = @take = Foley::Take.new(rate: RATE, seed: name.sum + (variant * 101))

    def random = @take.random

    def record(sound, gain = 1.0) = Foley::Clip.record(sound, @take, gain:)

    def at(seconds) = @take.round(seconds)

    # Layers, each faded first, from the samples +at+ gives.
    def mix(*layers, at: [0] * layers.size) = Foley::Clip.mix(@take, layers.map { it.faded(@take, 0.008) }, at:)

    def burst(length:, freq:, q:, tau:, attack: 0.0004, gain: 1.0) = record(Foley::Burst.new(filter: Foley::Filter.new(:bandpass, freq, q), attack:, fall: tau, length:), gain)

    def thump(length:, freq:, drop:, tau:, gain: 1.0) = record(Foley::Thump.new(pitch: freq, drop:, glide: 0.03, fall: tau, attack: 0.002, length:), gain)

    def slide(length: 0.24, freq: 1700) = record(Foley::Slide.new(band: Foley::Filter.new(:bandpass, freq, 0.6), sheen: Foley::Filter.new(:highpass, 6000, 0.707),
      grain: Foley::Filter.new(:lowpass, 40, 0.707), shimmer: 0.12, roughness: 6, length:))

    def tick
      paper = burst(length: 0.07, freq: random.rand(2100..3300), q: 0.9, tau: 0.008)
      felt = burst(length: 0.08, freq: random.rand(380..520), q: 0.7, tau: 0.016, gain: 0.9)
      body = thump(length: 0.09, freq: random.rand(120..160), drop: 0.3, tau: 0.02, gain: 0.35)
      mix(paper, felt, body)
    end

    def snap = mix(burst(length: 0.04, freq: random.rand(3000..4600), q: 1.3, tau: 0.004),
      burst(length: 0.05, freq: random.rand(900..1300), q: 0.8, tau: 0.007, gain: 0.5))

    def flick
      air = Foley::Filter.new(:highpass, random.rand(3500..5000), 0.707)
      flick = record(Foley::Puff.new(filter: air, attack: 0.001, fall: 0.006, length: 0.06))
      mix(flick, burst(length: 0.04, freq: 1800, q: 2.0, tau: 0.004, gain: 0.5), at: [0, at(0.004)])
    end

    def swish(length:) = record(Foley::Swish.new(band: Foley::Filter.new(:bandpass, 700, 1.4), span: 3200, curve: 1.3, length:))

    def tap
      knock = -> (gain) { mix(thump(length: 0.12, freq: random.rand(95..120), drop: 0.25, tau: 0.035, gain:), burst(length: 0.06, freq: 850, q: 0.9, tau: 0.01, gain: gain * 0.8)) }
      mix(knock.(1.0), knock.(0.55), at: [0, at(random.rand(0.075..0.095))])
    end

    def bridge
      out = Foley::Track.new(@take, size: at(0.6))
      time = 0.0
      48.times do |index|
        swell = Math.sin(Math::PI * (index / 47.0))
        time += 0.004 + (0.012 * ((2 * (index / 47.0)) - 1).abs)
        out.add(burst(length: 0.03, freq: 2400 + (1600 * swell), q: 1.1, tau: 0.004, gain: 0.35 + (0.65 * swell)), at: at(time))
      end
      mix(out.clips.first, slide(length: 0.5, freq: 1300).scaled(0.35))
    end

    def gather(length: 0.8)
      layers = Array.new(10) { slide(length: random.rand(0.2..0.4), freq: random.rand(1200..2400)) }
      offsets = layers.map { at(random.rand(0.0..(length - 0.4))) }
      mix(*layers.map { it.scaled(0.45) }, at: offsets)
    end

    def chime(notes:, length: 2.4, spacing: 0.09)
      voices = notes.map { record(Foley::Bell.new(pitch: it, partials: CHIME, decay: 0.7, damping: 0, attack: 0.004, length:)) }
      mix(*voices.map { it.faded(@take, 0.4) }, at: notes.each_index.map { at(it * spacing) })
    end

    def metal(base:, ratios:, length:, tau:, attack_gain: 0.6, body: 0.0)
      partials = record(Foley::Metal.new(pitch: base, partials: ratios.map { Foley::Partial.new(*it) }, ring: tau, beat: 2.3, spread: 0.6, attack: 0.0008, length:))
      layers = [partials, burst(length: 0.06, freq: 5200, q: 0.9, tau: 0.012, gain: attack_gain)]
      layers << thump(length: 0.25, freq: 140, drop: 0.3, tau: 0.06, gain: body) if body.positive?
      mix(*layers)
    end

    def ring
      scrape = record(Foley::Scrape.new(band: Foley::Filter.new(:bandpass, 1800, 3.0), span: 5200, every: 64, length: 0.32), 0.55)
      tone = metal(base: 1567.98, ratios: [[1.0, 1.0], [2.31, 0.4], [3.98, 0.18]], length: 1.8, tau: 0.7, attack_gain: 0.15)
      mix(scrape, tone, at: [0, at(0.24)])
    end

    def clang = metal(base: 523.25, ratios: [[1.0, 1.0], [1.58, 0.7], [2.41, 0.55], [3.73, 0.35], [5.17, 0.2]], length: 1.6, tau: 0.45, attack_gain: 1.0, body: 0.8)

    # The variant's mono samples, faded and normalized, and its room.
    def finish(clip, peak) = clip.faded(@take, 0.008).normalized(peak).then { [it, ROOM.apply(it, @take)] }
  end

  RECIPES = {
    "tick" => -> { tick },
    "snap" => -> { snap },
    "flick" => -> { flick },
    "slide" => -> { slide(length: random.rand(0.2..0.32)) },
    "swish" => -> { swish(length: random.rand(0.18..0.26)) },
    "tap" => -> { tap },
    "bridge" => -> { bridge },
    "gather" => -> { gather },
    "chime_low" => -> { chime(notes: [293.66, 440.0], length: 3.2, spacing: 0.14) },
    "chime_high" => -> { chime(notes: [587.33, 880.0, 1174.66], length: 2.6) },
    "rise" => -> { chime(notes: [587.33, 739.99, 880.0, 1174.66], length: 1.8, spacing: 0.06) },
    "ring" => -> { ring },
    "clink" => -> { metal(base: 2349.32, ratios: [[1.0, 1.0], [2.76, 0.35], [5.4, 0.12]], length: 0.9, tau: 0.25, attack_gain: 0.25) },
    "clang" => -> { clang },
  }.freeze

  def self.names = SOUNDS.map { "#{it['name']}/#{it['variant']}" }

  # The SHA-256 of a variant's mono levels as doubles, and of its dry and
  # room WAVE files.
  def self.digest(key)
    name, variant = key.split("/")
    recipe = Recipe.new(name, variant.to_i)
    mono, room = recipe.finish(recipe.instance_exec(&RECIPES.fetch(name)), PEAKS.fetch(name))
    { "mono" => sha(mono.levels.pack("E*")), "dry" => sha(wave([mono])), "room" => sha(wave(room)) }
  end

  def self.wave(clips) = Foley::Wave.new(clips, rate: RATE).encoded

  def self.sha(bytes) = Digest::SHA256.hexdigest(bytes)
end
