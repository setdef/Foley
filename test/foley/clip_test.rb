# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class ClipTest < Minitest::Test
  def setup = @take = Foley::Take.new(rate: 10, seed: 1)

  def test_records_each_level_of_a_sound_times_the_gain = assert_equal [0.0, 0.5, 1.0], Foley::Clip.record(Ramp.new(size: 3), @take, gain: 0.5).levels

  def test_plays_back_its_levels = assert_equal [0.25, -0.5], Foley::Clip.new([0.25, -0.5]).voice.levels

  def test_the_loudest_level_ignores_sign = assert_in_delta 0.5, Foley::Clip.new([0.25, -0.5]).loudest

  def test_an_empty_clip_is_silent = assert_in_delta 0.0, Foley::Clip.new([]).loudest

  def test_scaled_multiplies_each_level = assert_equal [0.5, -1.0], Foley::Clip.new([0.25, -0.5]).scaled(2.0).levels

  def test_normalized_brings_the_loudest_level_to_the_peak = assert_equal [0.5, -1.0, 0.25], Foley::Clip.new([0.125, -0.25, 0.0625]).normalized(1.0).levels

  def test_normalized_multiplies_by_the_peak_before_it_divides
    level = 0.1

    assert_equal [level * 0.7 / 0.3, 0.7], Foley::Clip.new([level, 0.3]).normalized(0.7).levels
  end

  def test_a_silent_clip_stays_silent_when_normalized = assert_equal [0.0, 0.0], Foley::Clip.new([0.0, 0.0]).normalized(0.9).levels

  def test_faded_falls_to_silence_over_its_last_samples = assert_equal [1.0, 1.0, 1.0, 2 / 3.0, 1 / 3.0], Foley::Clip.new([1.0] * 5).faded(@take, 0.3).levels

  def test_a_fade_longer_than_the_clip_fades_all_of_it = assert_equal [1.0, 0.5], Foley::Clip.new([1.0, 1.0]).faded(@take, 1.0).levels
end
