# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  module Curve
    TURN = 2 * Math::PI

    def self.sine(pitch, time, multiple = 1.0) = Math.sin(multiple * TURN * pitch * time)

    def self.rise(time, attack) = [time / attack, 1.0].min

    def self.decay(time, rate) = Math.exp(-time * rate)

    def self.fall(time, tau) = Math.exp(-time / tau)

    def self.release(time, length, over) = [(length - time) / over, 1.0].min
  end
end
