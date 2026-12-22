# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# The instruments' levels, each checked against its formula at a few times.
class InstrumentsTest < Minitest::Test
  TURN = 2 * Math::PI

  def setup = @take = Foley::Take.new(rate: 10, seed: 4)

  def test_a_sound_lasts_the_nearest_number_of_samples_to_its_length = assert_equal 3, Foley::Hat.new(decay: 1, length: 0.26).voice(@take).size

  def test_each_level_is_the_level_at_the_time_of_its_sample
    kick = Foley::Kick.new(pitch: 48, sweep: 110, snap: 28, decay: 9, length: 0.3)

    assert_equal [0.0, 0.1, 0.2].map { kick.level(it) }, kick.voice(@take).levels
  end

  def test_a_kick_falls_from_its_pitch_plus_its_sweep_to_its_pitch
    kick = Foley::Kick.new(pitch: 48, sweep: 110, snap: 28, decay: 9, length: 0.3)
    expected = Math.sin(TURN * ((48 * 0.05) + ((110 / 28.0) * (1 - Math.exp(-0.05 * 28))))) * Math.exp(-0.05 * 9)

    assert_equal expected, kick.level(0.05)
  end

  def test_a_hit_mixes_noise_and_a_tone_that_die_away_together
    hit = Foley::Hit.new(noise: 0.8, pitch: 190, tone: 0.5, decay: 18, length: 0.3)

    assert_equal ((0.25 * 0.8) + (Math.sin(TURN * 190 * 0.1) * 0.5)) * Math.exp(-0.1 * 18), hit.level(0.1, 0.25)
  end

  def test_a_hit_draws_white_noise_from_the_take
    random = Random.new(4)
    hit = Foley::Hit.new(noise: 1.0, pitch: 0, tone: 0.0, decay: 0, length: 0.2)

    assert_equal Array.new(2) { (random.rand * 2) - 1 }, hit.voice(@take).levels
  end

  def test_a_hat_draws_hiss_from_the_take
    random = Random.new(4)
    draws = Array.new(3) { (random.rand * 2) - 1 }

    assert_equal [draws[0], draws[1] - draws[0], draws[2] - draws[1]], Foley::Hat.new(decay: 0, length: 0.3).voice(@take).levels
  end

  def test_a_hat_dies_away = assert_equal 0.5 * Math.exp(-0.1 * 70), Foley::Hat.new(decay: 70, length: 0.06).level(0.1, 0.5)

  def test_a_crash_rises_dies_away_and_is_released_at_its_end
    crash = Foley::Crash.new(decay: 1.8, attack: 0.003, release: 1.0, length: 4.0)

    assert_equal 0.5 * (Math.exp(-3.5 * 1.8) * 1 * (0.5 / 1.0)), crash.level(3.5, 0.5)
  end

  def test_a_crash_draws_hiss_from_the_take
    random = Random.new(4)
    draws = Array.new(2) { (random.rand * 2) - 1 }
    crash = Foley::Crash.new(decay: 1.8, attack: 0.05, release: 1.0, length: 0.2)

    assert_equal [crash.level(0.0, draws[0]), crash.level(0.1, draws[1] - draws[0])], crash.voice(@take).levels
  end

  def test_a_bass_has_its_overtone_under_one_envelope
    bass = Foley::Bass.new(pitch: 55.0, overtone: Foley::Partial.new(2, 0.35), attack: 0.01, decay: 2.2, release: 0.03, length: 0.45)
    envelope = (0.005 / 0.01) * Math.exp(-0.005 * 2.2) * 1

    assert_equal (Math.sin(TURN * 55.0 * 0.005) + (0.35 * Math.sin(2 * TURN * 55.0 * 0.005))) * envelope, bass.level(0.005)
  end

  def test_a_pluck_dies_away_then_rises_in_that_order
    pluck = Foley::Pluck.new(pitch: 440.0, overtone: Foley::Partial.new(3, 0.25), decay: 7, attack: 0.004, length: 0.6)
    tone = Math.sin(TURN * 440.0 * 0.001) + (0.25 * Math.sin(3 * TURN * 440.0 * 0.001))

    assert_equal tone * Math.exp(-0.001 * 7) * (0.001 / 0.004), pluck.level(0.001)
  end

  def test_a_pad_sums_each_pitch_and_its_detuned_twin
    pad = Foley::Pad.new(pitches: [220.0, 330.0], detune: 1.003, chorus: 0.3, attack: 1.2, release: 1.0, length: 2.2)
    voices = [220.0, 330.0].sum { Math.sin(TURN * it * 0.6) + (0.3 * Math.sin(TURN * it * 1.003 * 0.6)) }

    assert_equal voices * ((0.6 / 1.2) * 1), pad.level(0.6)
  end

  def test_a_bells_partials_die_away_faster_the_higher_they_are
    partials = [Foley::Partial.new(1.0, 1.0), Foley::Partial.new(2.76, 0.45)]
    bell = Foley::Bell.new(pitch: 1000.0, partials:, decay: 1.4, damping: 1.0, attack: 0.002, length: 3.5)
    expected = [[1.0, 1.0], [2.76, 0.45]].sum { |ratio, level| level * Math.sin(TURN * 1000.0 * ratio * 0.5) * Math.exp(-0.5 * (1.0 + ratio) / 1.4) }

    assert_equal expected * 1, bell.voice(Foley::Take.new(rate: 2, seed: 1)).levels[1]
  end

  def test_midi_note_69_is_440_hertz_and_each_octave_doubles = assert_equal [440.0, 880.0, 220.0], [69, 81, 57].map { Foley.hertz(it) }

  def test_mastering_fades_in_and_out_and_clips_softly
    master = Foley::Master.new(fade_in: 0.2, fade_out: 0.3, drive: 1.2)
    levels = Foley::Clip.new([0.5] * 6).mastered(master, @take).levels

    assert_equal [0, 1, 2, 3, 4, 5].map { |index| Math.tanh(0.5 * [index / 2.0, 1].min * [(6 - index) / 3.0, 1].min * 1.2) }, levels
  end
end
