# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Tone
    class Player
      def initialize(source, envelope)
        @source = source
        @envelope = envelope
      end

      def call(index) = @source.next * @envelope.at(index)
    end
  end
end
