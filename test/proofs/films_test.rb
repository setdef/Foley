# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"
require "proof"
require_relative "films"

# Each film renders in a Ruby of its own, so that the three run at once.
class FilmsTest < Minitest::Test
  PROOFS = FilmsProof.names.to_h { [it, Proof.new("films", it)] }

  FilmsProof.names.each do |name|
    define_method(:"test_the_music_of_#{name}_is_the_same_sample_for_sample") do
      film = FilmsProof::FILMS.fetch(name)

      assert_equal({ name => { "wave" => film["sha256"], "mastered" => film["mastered"].fetch(Proof::PLATFORM) } }, PROOFS.fetch(name).digests)
    end
  end
end
