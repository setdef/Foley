# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Scrape < Data.define(:band, :span, :every, :length)
    def voice(take) = Voice.new(size: take.round(length), level: Scraping.new(self, take))

    def pitch(time) = band.pitch + swept(time)

    def due?(index) = (index % every).zero?

    private def swept(time) = span * time / length

    def swell(time) = Math.sin(Math::PI * time / length)
  end
end
