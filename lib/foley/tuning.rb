# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Tuning
    def self.angle(pitch, rate) = Curve::TURN * audible(pitch, rate) / rate

    def self.width(angle, sharpness) = Math.sin(angle) / (2 * sharpness)

    # The numerators of a lowpass or a highpass: half +edge+ either side of
    # +edge+ itself, its sign flipped for a highpass.
    def self.edges(edge, sign)
      half = edge / 2
      [half, sign * edge, half]
    end

    def self.audible(pitch, rate) = pitch.clamp(20, (rate / 2) - 100)

    def initialize(filter, rate)
      angle = Tuning.angle(filter.pitch, rate)
      @cos = Math.cos(angle)
      @alpha = Tuning.width(angle, filter.q)
      @scale = 1 + @alpha
    end

    def gains(kind) = Gains.new(forward(kind), backward)

    def lowpass = Tuning.edges(1 - @cos, 1.0)

    def highpass = Tuning.edges(1 + @cos, -1.0)

    def bandpass = [@alpha, 0.0, -@alpha]

    private def forward(kind) = public_send(kind).map { it / @scale }

    private def backward = [-2 * @cos / @scale, (1 - @alpha) / @scale]
  end
end
