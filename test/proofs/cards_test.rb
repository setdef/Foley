# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"
require "proof"
require_relative "cards"

class CardsTest < Minitest::Test
  PROOF = Proof.new("cards")

  def test_every_variant_of_every_sound_is_the_games_sample_for_sample
    expected = CardsProof::SOUNDS.to_h { ["#{it['name']}/#{it['variant']}", { "mono" => it["mono"].fetch(Proof::PLATFORM), "dry" => it["dry"], "room" => it["room"] }] }

    assert_equal expected, PROOF.digests
  end
end
