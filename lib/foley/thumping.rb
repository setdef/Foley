# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Thumping
    def initialize(thump, take)
      @thump = thump
      @take = take
      @phase = 0.0
    end

    def call(index)
      time = @take.time(index)
      @phase += step(time)
      @thump.shape(Math.sin(@phase), time)
    end

    private def step(time) = Curve::TURN * @thump.frequency(time) / @take.rate
  end
end
