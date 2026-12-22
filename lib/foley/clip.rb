# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Clip < Data.define(:levels)
    def self.record(sound, take, gain: 1.0) = new(sound.voice(take).levels).scaled(gain)

    def self.mix(take, clips, at: [0] * clips.size) = Mixdown.new(take, clips, at).clip

    def size = levels.size

    def voice(*) = Voice.new(size:, level: levels.method(:fetch))

    def loudest = levels.map(&:abs).max.to_f

    def scaled(factor) = map(Stretch.new(factor, 1.0))

    def normalized(peak)
      most = loudest
      most.positive? ? map(Stretch.new(peak, most)) : self
    end

    def mastered(master, take) = map(Mastering.new(master, take.rate, size))

    def map(change) = with(levels: levels.each_with_index.map { |level, index| change.call(level, index) })

    def faded(take, seconds) = map(Fade.new(size, take.round(seconds)))
  end
end
