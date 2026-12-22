# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Tone
    class Envelope
      def initialize(attack, size)
        @attack = attack
        @size = size
      end

      def at(index) = (index < @attack) ? index / @attack : falling(index)

      private def falling(index) = (1 - ((index - @attack) / (@size - @attack))) ** 2
    end
  end
end
