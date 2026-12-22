# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class FaderTest < Minitest::Test
  Fader = Foley::Fader

  def test_sends_its_gain_alone_to_one_channel = assert_equal [0.5], Fader.new(gain: 0.5, pan: 1.0).factors(1)

  def test_is_at_unity_gain_in_the_middle_unless_told = assert_equal Fader.new(gain: 1.0, pan: 0.0), Fader.new

  def test_equal_power_keeps_a_sounds_power_wherever_it_is = [-1.0, -0.3, 0.0, 0.8].each { |pan| assert_in_delta 0.25, Fader.new(gain: 0.5, pan:).factors(2).sum { it ** 2 } }

  def test_the_middle_sends_as_much_to_each_side = assert_in_delta(*Fader.new.factors(2))

  def test_hard_left_sends_nothing_to_the_right = assert_in_delta 0.0, Fader.new(pan: -1.0).factors(2).last
end
