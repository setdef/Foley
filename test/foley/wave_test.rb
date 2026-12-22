# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class WaveTest < Minitest::Test
  def test_writes_a_mono_wave_file_of_16_bit_samples
    bytes = Foley::Wave.new([Foley::Clip.new([0.0, 1.0, -1.0, 2.0])], rate: 8000).encoded

    assert_equal ["RIFF", 44, "WAVE", "fmt ", 16, 1, 1, 8000, 16_000, 2, 16, "data", 8, [0, 32_767, -32_767, 32_767]], unpack(bytes)
  end

  def test_interleaves_the_channels_of_a_stereo_file
    bytes = Foley::Wave.new([Foley::Clip.new([0.5, 0.25]), Foley::Clip.new([-0.5, -0.25])], rate: 100).encoded

    assert_equal [2, 100, 400, 4, [16_384, -16_384, 8192, -8192]], unpack(bytes).values_at(6, 7, 8, 9, 13)
  end

  def test_scales_the_loudest_level_to_the_peak_in_decibels
    bytes = Foley::Wave.new([Foley::Clip.new([0.1, -0.2])], rate: 100, peak: -6).encoded

    assert_equal [8211, -16_422], unpack(bytes).last
  end

  def test_the_file_is_binary = assert_equal Encoding::BINARY, Foley::Wave.new([Foley::Clip.new([])], rate: 1).encoded.encoding

  private def unpack(bytes) = [*bytes.unpack("a4Va4a4VvvVVvva4V"), bytes.byteslice(44..).unpack("s<*")]
end
