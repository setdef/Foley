# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Ringing
    def initialize(bell, take)
      @ringers = bell.ringers
      @attack = bell.attack
      @take = take
    end

    def call(index)
      time = @take.time(index)
      @ringers.sum { it.at(time) } * Curve.rise(time, @attack)
    end
  end
end
