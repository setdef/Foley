# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Channel
    def initialize(size) = @levels = Array.new(size, 0.0)

    def size = @levels.size

    def room(at) = (size - at).clamp(0, size)

    def add(levels, at, factor) = levels.each_with_index { |level, index| @levels[at + index] += level * factor }

    def clip = Clip.new(@levels.dup)
  end
end
