# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Ringer < Data.define(:turns, :loudness, :damping, :decay)
    def at(time) = loudness * sounding(time) * dying(time)

    private def sounding(time) = Math.sin(turns * time)

    private def dying(time) = Math.exp(fading(time))

    private def fading(time) = -time * damping / decay
  end
end
