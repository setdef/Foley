# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Swish < Data.define(:band, :span, :curve, :length)
    def voice(take) = Voice.new(size: take.round(length), level: Swishing.new(self, take))

    def pitch(progress) = band.pitch + swept(progress)

    private def swept(progress) = span * (progress ** curve)

    def self.swell(progress) = Math.sin(Math::PI * progress) ** 2
  end
end
