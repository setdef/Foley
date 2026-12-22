# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Filter < Data.define(:kind, :pitch, :q)
    KINDS = { lowpass: :lowpass, highpass: :highpass, bandpass: :bandpass }.freeze

    def start(rate) = Biquad.new(self, rate)

    def gains(rate) = Tuning.new(self, rate).gains(KINDS.fetch(kind))
  end
end
