# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Sliding
    def initialize(slide, take)
      @slide = slide
      @take = take
      @size = take.round(slide.length)
      @filters = slide.filters(take.rate)
    end

    def call(index) = textured(Slide.swell(index.to_f / @size))

    # The grain's draw comes first, then the band's and the sheen's.
    private def textured(swell) = rubbed(swell, @slide.rough(drawn(0)))

    private def rubbed(swell, rough) = blended * swell * rough

    private def blended = @slide.blend(drawn(1), drawn(2))

    private def drawn(filter) = @filters.fetch(filter).call(@take.noise)
  end
end
