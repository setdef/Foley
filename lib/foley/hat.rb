# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Hat < Data.define(:decay, :length)
    include Noisy

    def level(time, drawn) = drawn * Curve.decay(time, decay)

    def source = Hiss
  end
end
