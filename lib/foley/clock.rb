# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Clock
    def initialize(sound, take)
      @sound = sound
      @take = take
    end

    def call(index) = @sound.level(@take.time(index))
  end

  class NoisyClock
    def initialize(sound, take)
      @sound = sound
      @take = take
      @noise = sound.source.new(take)
    end

    def call(index) = @sound.level(@take.time(index), @noise.next)
  end

  module Timed
    def voice(take) = Voice.new(size: take.round(length), level: Clock.new(self, take))
  end

  module Noisy
    def voice(take) = Voice.new(size: take.round(length), level: NoisyClock.new(self, take))
  end
end
