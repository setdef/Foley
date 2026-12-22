# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Strike
    def initialize(metal, partial, index)
      @metal = metal
      @frequency = metal.pitch * partial.ratio
      @level = partial.level
      @index = index
    end

    def at(time) = loud(time) * Curve.fall(time, tau)

    private def loud(time) = pair(time) * 0.5 * @level

    private def pair(time) = Curve.sine(@frequency, time) + Curve.sine(twin, time)

    private def twin = @frequency + @metal.beat + @index

    private def tau = @metal.ring / (1 + (@index * @metal.spread))
  end
end
