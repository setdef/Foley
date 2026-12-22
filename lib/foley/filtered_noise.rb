# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class FilteredNoise
    def initialize(sound, take)
      @sound = sound
      @take = take
      @filter = sound.filter.start(take.rate)
    end

    def call(index) = @sound.shape(@filter.call(@take.noise), @take.time(index))
  end
end
