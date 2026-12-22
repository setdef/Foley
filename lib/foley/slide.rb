# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Slide < Data.define(:band, :sheen, :grain, :shimmer, :roughness, :length)
    def voice(take) = Voice.new(size: take.round(length), level: Sliding.new(self, take))

    def filters(rate) = [grain, band, sheen].map { it.start(rate) }

    def self.swell(progress) = Math.sin(Math::PI * (progress ** 0.6)) ** 1.5 #: Float

    def rough(grained) = 1 + (grained * roughness)

    def blend(banded, sheened) = banded + (sheened * shimmer)
  end
end
