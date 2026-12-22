# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Delay
    def initialize(size)
      @buffer = Array.new(size, 0.0)
      @index = 0
    end

    def read = @buffer.fetch(@index)

    def write(level)
      @buffer[@index] = level
      @index = (@index + 1) % @buffer.size
    end
  end
end
