# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Tone
    class Glide
      def initialize(tone, rate, size)
        @from = tone.from
        @rate = rate
        @per_sample = Math.log(tone.to.to_f / @from) / size
      end

      def step(index) = @from * Math.exp(@per_sample * index) / @rate
    end
  end
end
