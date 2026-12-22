# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class TrackTest < Minitest::Test
  def setup = @take = Foley::Take.new(rate: 4, seed: 1)

  def test_adds_each_sound_from_its_sample_times_its_gain
    track = Foley::Track.new(@take, size: 5)
    track.add(clip(1.0, 2.0), at: 1, fader: Foley::Fader.new(gain: 0.5)).add(clip(1.0), at: 2)

    assert_equal [[0.0, 0.5, 2.0, 0.0, 0.0]], track.clips.map(&:levels)
  end

  def test_cuts_a_sound_off_at_the_end_and_renders_none_of_the_rest
    ramp = Ramp.new(size: 4)
    track = Foley::Track.new(@take, size: 3).add(ramp, at: 1)

    assert_equal [[0, 1], [0.0, 0.0, 1.0]], [ramp.asked, track.clips.first.levels]
  end

  def test_a_sound_after_the_end_adds_nothing = assert_equal [0.0], Foley::Track.new(@take, size: 1).add(clip(1.0), at: 3).clips.first.levels

  def test_pans_a_stereo_sound_with_equal_power
    fader = Foley::Fader.new(gain: 0.5, pan: 0.5)
    track = Foley::Track.new(@take, size: 1, channels: 2).add(clip(1.0), at: 0, fader:)

    assert_equal fader.factors(2), track.clips.map { it.levels.first }
  end

  def test_its_clips_are_copies = assert_equal [0.0], Foley::Track.new(@take, size: 1).tap { it.clips.first.levels[0] = 1.0 }.clips.first.levels

  private def clip(*levels) = Foley::Clip.new(levels)
end
