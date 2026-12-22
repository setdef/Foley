# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"
require "proof"
require_relative "dot_popper"

class DotPopperTest < Minitest::Test
  PROOF = Proof.new("dot_popper")

  def test_every_sound_is_dot_poppers_sample_for_sample
    expected = DotPopperProof::SOUNDS.to_h { [it["name"], it["sha256"].fetch(Proof::PLATFORM)] }

    assert_equal expected, PROOF.digests
  end
end
