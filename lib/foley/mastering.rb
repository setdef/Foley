# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Mastering
    def initialize(master, rate, size)
      @drive = master.drive
      @fade_in = master.fade_in * rate
      @fade_out = master.fade_out * rate
      @size = size
    end

    def call(level, index) = Math.tanh(level * rising(index) * falling(index) * @drive)

    private def rising(index) = [index / @fade_in, 1.0].min

    private def falling(index) = [(@size - index) / @fade_out, 1.0].min
  end
end
