# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Pcm
    FULL_SCALE = 32_767

    def initialize(gain) = @scale = gain * FULL_SCALE

    def pack(levels) = levels.map { sample(it) }.pack("s<*")

    private def sample(level) = (level.clamp(-1.0, 1.0) * @scale).round
  end
end
