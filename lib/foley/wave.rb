# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Wave
    HEADER = "a4Va4a4VvvVVvva4V"

    def initialize(clips, rate:, peak: nil)
      @clips = clips
      @rate = rate
      @peak = peak
    end

    def encoded
      data = pcm
      (header(data.bytesize) + data).b
    end

    private def pcm = Pcm.new(gain).pack(frames)

    private def frames = @clips.map(&:levels).transpose.flatten

    private def gain = @peak ? ceiling / @clips.map(&:loudest).max : 1.0

    def ceiling = 10 ** (@peak.to_f / 20.0) #: Float
    private :ceiling #: Float

    private def header(bytes)
      channels = @clips.size
      block = 2 * channels
      ["RIFF", 36 + bytes, "WAVE", "fmt ", 16, 1, channels, @rate, @rate * block, block, 16, "data", bytes].pack(HEADER)
    end
  end
end
