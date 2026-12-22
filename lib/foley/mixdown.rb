# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Mixdown
    def initialize(take, clips, offsets)
      @take = take
      @clips = clips
      @offsets = offsets
    end

    def clip = mixed.clips.first

    private def mixed = placed.reduce(Track.new(@take, size: reach)) { |track, (clip, offset)| track.add(clip, at: offset) }

    private def reach = placed.map { |clip, offset| clip.size + offset }.max || 0

    private def placed = @clips.each_with_index.map { |clip, index| [clip, @offsets.fetch(index)] }
  end
end
