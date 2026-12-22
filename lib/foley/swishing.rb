# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Swishing
    def initialize(swish, take)
      @swish = swish
      @take = take
      @size = take.round(swish.length)
      @filter = swish.band.start(take.rate)
    end

    def call(index) = swished(index.to_f / @size)

    private def swished(progress)
      @filter.retune(@swish.pitch(progress), @take.rate)
      filtered * Swish.swell(progress)
    end

    private def filtered = @filter.call(@take.noise)
  end
end
