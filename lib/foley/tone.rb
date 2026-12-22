# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Tone < Data.define(:wave, :from, :to, :length, :attack)
    SHAPES = {
      sine: -> (phase) { Math.sin(2 * Math::PI * phase) },
      triangle: -> (phase) { 1 - (4 * (phase - 0.5).abs) },
      square: -> (phase) { (phase < 0.5) ? 0.6 : -0.6 },
    }.freeze

    def voice(take)
      size = take.floor(length)
      Voice.new(size:, level: Player.new(source(take, size), envelope(take, size)))
    end

    private def source(take, size) = noise? ? Noise.new(take.random) : oscillator(take.rate, size)

    private def noise? = wave == :noise

    private def oscillator(rate, size) = Oscillator.new(SHAPES.fetch(wave), Glide.new(self, rate, size))

    private def envelope(take, size) = Envelope.new(attack * take.rate, size)
  end
end

%w[player glide oscillator noise envelope].each { require_relative "tone/#{it}" }
