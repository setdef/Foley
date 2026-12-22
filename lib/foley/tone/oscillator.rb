# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Tone
    class Oscillator
      def initialize(shape, glide)
        @shape = shape
        @glide = glide
        @phase = 0.0
        @index = -1
      end

      def next
        @index += 1
        @phase = (@phase + @glide.step(@index)) % 1.0
        @shape.call(@phase)
      end
    end
  end
end
