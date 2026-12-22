# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "digest"
require "json"
require "foley"

# Dot Popper's sounds, as Dot Popper renders them with Foley. Each sound is a
# patch: tones placed at a time with a volume, in one channel, normalized so
# that the loudest level is 0.9. dot_popper.json holds each patch's notes, and
# the SHA-256 of the samples Dot Popper's own synthesizer made of it, as
# doubles, on each platform.
module DotPopperProof
  RATE = 44_100
  PEAK = 0.9
  SOUNDS = JSON.parse(File.read(File.join(__dir__, "dot_popper.json")))

  # A patch's samples. Dot Popper starts each note at the sample playing at
  # its time, sizes the patch to hold its last note's end, and normalizes
  # by multiplying by PEAK / loudest.
  def self.render(notes)
    take = Foley::Take.new(rate: RATE, seed: 1)
    track = Foley::Track.new(take, size: take.ceil(notes.map { it["start"] + it["length"] }.max))
    notes.each { |note| track.add(tone(note), at: take.floor(note["start"]), fader: Foley::Fader.new(gain: note["volume"])) }
    clip = track.clips.first
    clip.loudest.zero? ? clip : clip.scaled(PEAK / clip.loudest)
  end

  def self.tone(note) = Foley::Tone.new(wave: note["wave"].to_sym, **note.slice("from", "to", "length", "attack").transform_keys(&:to_sym))

  def self.names = SOUNDS.map { it["name"] }

  def self.digest(name) = Digest::SHA256.hexdigest(render(SOUNDS.find { it["name"] == name }.fetch("notes")).levels.pack("E*"))
end
