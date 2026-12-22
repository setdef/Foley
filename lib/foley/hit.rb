# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Hit < Data.define(:noise, :pitch, :tone, :decay, :length)
    include Noisy

    def level(time, drawn) = (rattle(drawn) + ring(time)) * Curve.decay(time, decay)

    def source = WhiteNoise

    private def rattle(drawn) = drawn * noise

    private def ring(time) = Curve.sine(pitch, time) * tone
  end
end
