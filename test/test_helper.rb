# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "foley"

# A sound whose level at each sample is its index, and which notes each
# index it is asked for.
Ramp = Data.define(:size, :asked) do
  def initialize(size:, asked: []) = super

  def voice(*) = Foley::Voice.new(size:, level: -> (index) { asked << index and index.to_f })
end
