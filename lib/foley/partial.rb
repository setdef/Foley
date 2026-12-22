# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Partial < Data.define(:ratio, :level)
    def overtone(pitch, time) = level * Curve.sine(pitch, time, ratio)
  end
end
