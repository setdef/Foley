# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Stretch < Data.define(:peak, :most)
    def call(level, *) = level * peak / most
  end
end
