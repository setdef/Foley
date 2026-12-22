# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Metal < Data.define(:pitch, :partials, :ring, :beat, :spread, :attack, :length)
    include Timed

    def level(time) = struck(time) * Curve.rise(time, attack)

    def struck(time) = strikes.each.sum { it.at(time) } #: Float
    private :struck

    private def strikes = partials.each_with_index.map { |partial, index| Strike.new(self, partial, index) }
  end
end
