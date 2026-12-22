# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Reverberator
    def initialize(room, spread)
      @combs = Reverberator.lengths(Room::COMBS, spread).map { Comb.new(it, room) }
      @allpasses = Reverberator.lengths(Room::ALLPASSES, spread).map { Allpass.new(it) }
    end

    def self.lengths(delays, spread) = delays.map { it + spread }

    def call(input) = @allpasses.reduce(combed(input) * 0.25) { |level, allpass| allpass.call(level) }

    private def combed(input) = @combs.sum { it.call(input) }
  end
end
