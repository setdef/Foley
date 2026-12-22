# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Crash < Data.define(:decay, :attack, :release, :length)
    include Noisy

    def level(time, drawn) = drawn * envelope(time)

    def source = Hiss

    private def envelope(time) = dying(time) * rising(time) * ending(time)

    private def dying(time) = Curve.decay(time, decay)

    private def rising(time) = Curve.rise(time, attack)

    private def ending(time) = Curve.release(time, length, release)
  end
end
