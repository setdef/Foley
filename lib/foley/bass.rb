# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Bass < Data.define(:pitch, :overtone, :attack, :decay, :release, :length)
    include Timed

    def level(time) = tone(time) * envelope(time)

    private def tone(time) = Curve.sine(pitch, time) + overtone.overtone(pitch, time)

    private def envelope(time) = rising(time) * dying(time) * ending(time)

    private def rising(time) = Curve.rise(time, attack)

    private def dying(time) = Curve.decay(time, decay)

    private def ending(time) = Curve.release(time, length, release)
  end
end
