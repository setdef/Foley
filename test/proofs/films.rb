# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "digest"
require "json"
require "foley"

# The music of three short films, as their score renders it with Foley: a
# stereo track at 48 kHz, with one random stream seeded 42, mastered with a
# fade and a soft clip, and written 1 dB below full scale. films.json holds
# each film's length, every instrument call its score made, in order, with
# the arguments it passed, and the SHA-256 of the WAVE file the films' own
# synthesizer wrote, which is the same on every platform. The mastered levels
# of each channel, before they become 16-bit samples, are proved as well, as
# doubles, since 16 bits hide a difference in the last place; their digests
# differ by platform, as Dot Popper's do.
#
# The code that chose the notes and their times, the grooves and the chord
# progressions, stays with the films; films.json has only the calls it made.
module FilmsProof
  RATE = 48_000
  FILMS = JSON.parse(File.read(File.join(__dir__, "films.json")))

  KICK = Foley::Kick.new(pitch: 48, sweep: 110, snap: 28, decay: 9, length: 0.35)
  HAT = Foley::Hat.new(decay: 70, length: 0.06)
  SNARE = Foley::Hit.new(noise: 0.8, pitch: 190, tone: 0.5, decay: 18, length: 0.22)
  ENTER_KEY = Foley::Hit.new(noise: 0.5, pitch: 900, tone: 1.0, decay: 120, length: 0.05)
  BELL = [[1.0, 1.0], [2.0, 0.6], [2.76, 0.45], [5.4, 0.25], [8.93, 0.12]].map { Foley::Partial.new(*it) }
  MASTER = Foley::Master.new(fade_in: 0.3, fade_out: 1.5, drive: 1.2)

  # One film's score, played call by call onto a track.
  class Score
    def initialize(seconds)
      @take = Foley::Take.new(rate: RATE, seed: 42)
      @track = Foley::Track.new(@take, size: @take.ceil(seconds), channels: 2)
    end

    def play(calls) = calls.each { |name, *arguments| public_send(name, *arguments) }

    def mastered = @track.clips.map { it.mastered(MASTER, @take) }

    def wave = Foley::Wave.new(mastered, rate: RATE, peak: -1).encoded

    def kick(time, gain = 0.9) = add(KICK, time, gain)

    def hat(time, gain = 0.12, pan = 0.25) = add(HAT, time, gain, pan)

    def snare(time, gain = 0.3) = add(SNARE, time, gain, -0.05)

    def crash(time, length, gain) = add(Foley::Crash.new(decay: 1.8, attack: 0.003, release: 1.0, length:), time, gain)

    def bass(time, note, length, gain = 0.32) = add(Foley::Bass.new(pitch: Foley.hertz(note), overtone: Foley::Partial.new(2, 0.35), attack: 0.01, decay: 2.2, release: 0.03, length:), time, gain)

    def pad(time, notes, length, gain = 0.07) = add(Foley::Pad.new(pitches: notes.map { Foley.hertz(it) }, detune: 1.003, chorus: 0.3, attack: 1.2, release: 1.0, length:), time, gain)

    def pluck(time, note, gain = 0.16, pan = 0.0) = add(Foley::Pluck.new(pitch: Foley.hertz(note), overtone: Foley::Partial.new(3, 0.25), decay: 7, attack: 0.004, length: 0.6), time, gain, pan)

    def bell(time, note, gain, decay) = add(Foley::Bell.new(pitch: Foley.hertz(note), partials: BELL, decay:, damping: 1.0, attack: 0.002, length: decay * 2.5), time, gain)

    # A key's click: its pitch and its place drawn from the take, in that
    # order, before its noise.
    def key_click(time)
      random = @take.random
      click = Foley::Hit.new(noise: 0.6, pitch: 2600 + (random.rand * 1400), tone: 1.0, decay: 260, length: 0.025)
      add(click, time, 0.022, (random.rand * 0.6) - 0.3)
    end

    def enter_key(time) = add(ENTER_KEY, time, 0.05)

    private def add(sound, time, gain, pan = 0.0) = @track.add(sound, at: @take.round(time), fader: Foley::Fader.new(gain:, pan:))
  end

  def self.names = FILMS.keys

  # The SHA-256 of the film's WAVE file, and of each channel's mastered
  # levels, as doubles.
  def self.digest(name)
    film = FILMS.fetch(name)
    score = Score.new(film["seconds"]).tap { it.play(film["calls"]) }
    { "wave" => sha(score.wave), "mastered" => score.mastered.map { sha(it.levels.pack("E*")) } }
  end

  def self.sha(bytes) = Digest::SHA256.hexdigest(bytes)
end
