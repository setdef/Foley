# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Track
    def initialize(take, size:, channels: 1)
      @take = take
      @channels = Array.new(channels) { Channel.new(size) }
    end

    def add(sound, at:, fader: Fader.new)
      levels = rendered(sound, at)
      factors = fader.factors(@channels.size)
      @channels.each_with_index { |channel, index| channel.add(levels, at, factors.fetch(index)) }
      self
    end

    def clips = @channels.map(&:clip)

    private def rendered(sound, at) = sound.voice(@take).levels(@channels.first.room(at))
  end
end
