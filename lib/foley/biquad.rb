# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Biquad
    def initialize(filter, rate)
      @filter = filter
      @gains = filter.gains(rate)
      @inputs = [0.0, 0.0]
      @outputs = [0.0, 0.0]
    end

    def retune(pitch, rate) = @gains = @filter.with(pitch:).gains(rate)

    def call(input)
      output = response(input)
      @inputs = [input, @inputs.first]
      @outputs = [output, @outputs.first]
      output
    end

    private def response(input) = fed(input) - echo(0) - echo(1)

    private def fed(input) = current(input) + prior(1) + prior(2)

    private def current(input) = forward(0) * input

    private def prior(tap) = forward(tap) * @inputs.fetch(tap - 1)

    private def forward(tap) = @gains.forward.fetch(tap)

    private def echo(tap) = @gains.backward.fetch(tap) * @outputs.fetch(tap)
  end
end
