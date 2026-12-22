# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Scraping
    def initialize(scrape, take)
      @scrape = scrape
      @take = take
      @filter = scrape.band.start(take.rate)
    end

    def call(index)
      time = @take.time(index)
      retune(time) if @scrape.due?(index)
      @filter.call(@take.noise) * @scrape.swell(time)
    end

    private def retune(time) = @filter.retune(@scrape.pitch(time), @take.rate)
  end
end
