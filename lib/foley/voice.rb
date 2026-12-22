# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Voice < Data.define(:size, :level)
    def levels(limit = size) = Array.new(size.clamp(0, limit)) { level.call(it) }
  end
end
