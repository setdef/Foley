# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Take
    attr_reader :rate, :random

    def initialize(rate:, seed:)
      @rate = rate
      @random = Random.new(seed)
    end

    def noise = (@random.rand * 2) - 1

    def time(index) = index.to_f / rate

    def round(seconds) = (seconds * rate).round

    def floor(seconds) = (seconds * rate).floor

    def ceil(seconds) = (seconds * rate).ceil
  end
end
