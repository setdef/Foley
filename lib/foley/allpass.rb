# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Allpass
    def initialize(size) = @delay = Delay.new(size)

    def call(input)
      held = @delay.read
      @delay.write(input + (held * 0.5))
      held - input
    end
  end
end
