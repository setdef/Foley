# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Tone
    class Noise
      def initialize(random) = @random = random

      def next = @random.rand(-1.0..1.0)
    end
  end
end
