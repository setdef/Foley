# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# The instruments that filter noise, and the room, each checked against its
# formula.
class TableTest < Minitest::Test
  def setup = @take = Foley::Take.new(rate: 1000, seed: 6)

  def test_a_biquad_runs_the_difference_equation_on_its_gains
    gains = Foley::Filter.new(:lowpass, 100, 0.707).gains(1000)
    (b0, b1, b2), (a1, a2) = gains.forward, gains.backward
    first = b0 * 1.0
    second = (b0 * 0.5) + (b1 * 1.0) + (b2 * 0.0) - (a1 * first) - (a2 * 0.0)

    assert_equal [first, second], Foley::Filter.new(:lowpass, 100, 0.707).start(1000).then { [it.call(1.0), it.call(0.5)] }
  end

  def test_the_cookbooks_gains_for_each_kind
    angle = 2 * Math::PI * 100 / 1000
    cos = Math.cos(angle)
    alpha = Math.sin(angle) / (2 * 0.5)
    expected = { lowpass: [(1 - cos) / 2, 1 - cos, (1 - cos) / 2], highpass: [(1 + cos) / 2, -(1 + cos), (1 + cos) / 2], bandpass: [alpha, 0.0, -alpha] }

    expected.each { |kind, numerators| assert_equal numerators.map { it / (1 + alpha) }, Foley::Filter.new(kind, 100, 0.5).gains(1000).forward }
    assert_equal [-2 * cos / (1 + alpha), (1 - alpha) / (1 + alpha)], Foley::Filter.new(:bandpass, 100, 0.5).gains(1000).backward
  end

  def test_a_filter_keeps_its_pitch_between_20_hertz_and_100_below_half_the_rate
    assert_equal Foley::Filter.new(:lowpass, 20, 1.0).gains(1000), Foley::Filter.new(:lowpass, 5, 1.0).gains(1000)
    assert_equal Foley::Filter.new(:lowpass, 400, 1.0).gains(1000), Foley::Filter.new(:lowpass, 450, 1.0).gains(1000)
  end

  def test_a_kind_it_doesnt_know_raises = assert_raises(KeyError) { Foley::Filter.new(:notch, 100, 1.0).gains(1000) }

  def test_retuning_keeps_what_the_filter_remembers
    retuned = Foley::Filter.new(:lowpass, 100, 0.707).start(1000).tap { it.call(1.0) }.tap { it.retune(200, 1000) }
    fresh = Foley::Filter.new(:lowpass, 200, 0.707).start(1000)

    refute_equal fresh.call(0.5), retuned.call(0.5)
  end

  def test_a_burst_is_filtered_noise_under_a_rise_times_a_fall
    burst = Foley::Burst.new(filter: Foley::Filter.new(:bandpass, 300, 1.0), attack: 0.002, fall: 0.01, length: 0.004)

    assert_equal filtered(burst.filter, 4).each_with_index.map { |level, index| level * ([index / 1000.0 / 0.002, 1.0].min * Math.exp(-index / 1000.0 / 0.01)) }, burst.voice(@take).levels
  end

  def test_a_puff_falls_then_rises_in_that_order
    puff = Foley::Puff.new(filter: Foley::Filter.new(:highpass, 300, 0.707), attack: 0.002, fall: 0.01, length: 0.004)

    assert_equal filtered(puff.filter, 4).each_with_index.map { |level, index| level * Math.exp(-index / 1000.0 / 0.01) * [index / 1000.0 / 0.002, 1.0].min }, puff.voice(@take).levels
  end

  def test_a_thump_steps_its_phase_by_its_falling_frequency
    thump = Foley::Thump.new(pitch: 100, drop: 0.3, glide: 0.03, fall: 0.02, attack: 0.002, length: 0.002)
    phase = Foley::Curve::TURN * thump.frequency(0.0) / 1000

    assert_equal [thump.shape(Math.sin(phase), 0.0), thump.shape(Math.sin(phase + (Foley::Curve::TURN * thump.frequency(0.001) / 1000)), 0.001)], thump.voice(@take).levels
    assert_in_delta 70.0, thump.frequency(100.0)
  end

  def test_a_slide_draws_its_grain_then_its_band_then_its_sheen
    filters = [Foley::Filter.new(:lowpass, 40, 0.707), Foley::Filter.new(:bandpass, 500, 0.6), Foley::Filter.new(:highpass, 300, 0.707)]
    slide = Foley::Slide.new(band: filters[1], sheen: filters[2], grain: filters[0], shimmer: 0.12, roughness: 6, length: 0.004)
    started = filters.map { it.start(1000) }
    random = Random.new(6)
    expected = Array.new(4) do |index|
      grain, band, sheen = started.map { it.call((random.rand * 2) - 1) }
      (band + (sheen * 0.12)) * (Math.sin(Math::PI * ((index / 4.0) ** 0.6)) ** 1.5) * (1 + (grain * 6))
    end

    assert_equal expected, slide.voice(@take).levels
  end

  def test_a_swish_sweeps_its_band_up_as_it_swells
    swish = Foley::Swish.new(band: Foley::Filter.new(:bandpass, 100, 1.4), span: 200, curve: 1.3, length: 0.004)

    assert_equal [100.0, 300.0], [swish.pitch(0.0), swish.pitch(1.0)]
    assert_equal [0.0, 1.0], [Foley::Swish.swell(0.0), Foley::Swish.swell(0.5)]
    assert_equal sweep(swish.band, 4) { |progress| [swish.pitch(progress), Foley::Swish.swell(progress)] }, swish.voice(@take).levels
  end

  def test_a_scrape_retunes_its_band_every_so_many_samples
    scrape = Foley::Scrape.new(band: Foley::Filter.new(:bandpass, 100, 3.0), span: 200, every: 2, length: 0.004)
    filter = scrape.band.start(1000)
    random = Random.new(6)
    expected = Array.new(4) do |index|
      filter.retune(scrape.pitch(index / 1000.0), 1000) if index.even?
      filter.call((random.rand * 2) - 1) * scrape.swell(index / 1000.0)
    end

    assert_equal expected, scrape.voice(@take).levels
  end

  def test_metals_partials_each_beat_against_a_twin_and_die_away_faster_the_higher_they_are
    metal = Foley::Metal.new(pitch: 100.0, partials: [Foley::Partial.new(1.0, 1.0), Foley::Partial.new(2.0, 0.5)], ring: 0.5, beat: 2.3, spread: 0.6, attack: 0.0008, length: 0.01)
    expected = [[1.0, 1.0], [2.0, 0.5]].each_with_index.sum do |(ratio, level), index|
      frequency = 100.0 * ratio
      pair = Math.sin(2 * Math::PI * frequency * 0.005) + Math.sin(2 * Math::PI * (frequency + 2.3 + index) * 0.005)
      (pair * 0.5 * level) * Math.exp(-0.005 / (0.5 / (1 + (index * 0.6))))
    end

    assert_equal expected * 1.0, metal.level(0.005)
  end

  def test_a_room_answers_in_two_channels_with_a_tail
    left, right = Foley::Room.new(feedback: 0.72, damping: 0.45, spread: 23, tail: 0.25, level: 0.16).apply(Foley::Clip.new([1.0] * 700), @take)

    assert_equal [950, 950], [left.size, right.size]
    assert_equal [0.0, 0.0], [left.levels.first, right.levels.first]
    refute_equal left.levels, right.levels
  end

  def test_a_comb_echoes_its_input_a_buffer_later_with_damped_feedback
    room = Foley::Room.new(feedback: 0.5, damping: 0.25, spread: 0, tail: 0.0, level: 1.0)
    comb = Foley::Comb.new(2, room)

    assert_equal [0.0, 0.0, 1.0, 0.0, 0.75 * 0.5, 0.75 * 0.25 * 0.5], [1.0, 0.0, 0.0, 0.0, 0.0, 0.0].map { comb.call(it) }
  end

  def test_an_allpass_gives_back_what_it_held_less_what_comes_in
    allpass = Foley::Allpass.new(2)

    assert_equal [-1.0, 0.0, 1.0], [1.0, 0.0, 0.0].map { allpass.call(it) }
  end

  def test_clips_mix_at_their_offsets_into_one_that_holds_them_all
    mixed = Foley::Clip.mix(@take, [Foley::Clip.new([1.0, 1.0]), Foley::Clip.new([0.5])], at: [0, 2])

    assert_equal [1.0, 1.0, 0.5], mixed.levels
  end

  def test_clips_mix_from_the_start_unless_told = assert_equal [1.5, 1.0], Foley::Clip.mix(@take, [Foley::Clip.new([1.0, 1.0]), Foley::Clip.new([0.5])]).levels

  def test_no_clips_mix_into_silence = assert_empty Foley::Clip.mix(@take, []).levels

  # Noise drawn from a take seeded as @take, through a fresh +filter+.
  private def filtered(filter, size)
    started = filter.start(1000)
    random = Random.new(6)
    Array.new(size) { started.call((random.rand * 2) - 1) }
  end

  # Noise through +filter+, retuned and swelled as the block gives for each
  # sample's progress.
  private def sweep(filter, size)
    started = filter.start(1000)
    random = Random.new(6)
    Array.new(size) do |index|
      pitch, swell = yield(index.to_f / size)
      started.retune(pitch, 1000)
      started.call((random.rand * 2) - 1) * swell
    end
  end
end
