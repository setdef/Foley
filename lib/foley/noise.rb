# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class WhiteNoise
    def initialize(take) = @take = take

    def next = @take.noise
  end

  class Hiss
    def initialize(take)
      @take = take
      @previous = 0.0
    end

    def next
      current = @take.noise
      high = current - @previous
      @previous = current
      high
    end
  end
end
