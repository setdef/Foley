# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Comb
    def initialize(size, room)
      @delay = Delay.new(size)
      @store = 0.0
      @room = room
    end

    def call(input)
      echo = @delay.read
      @store = damped(echo)
      @delay.write(input + (@store * @room.feedback))
      echo
    end

    private def damped(echo) = (echo * @room.kept) + (@store * @room.damping)
  end
end
