# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Kick < Data.define(:pitch, :sweep, :snap, :decay, :length)
    include Timed

    def level(time) = Math.sin(Curve::TURN * cycles(time)) * Curve.decay(time, decay)

    private def cycles(time) = (pitch * time) + drop(time)

    private def drop(time) = depth * (1 - Curve.decay(time, snap))

    private def depth = sweep.fdiv(snap)
  end
end
