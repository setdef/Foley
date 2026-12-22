# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

%w[take voice fade clip fader channel track pcm wave tone curve clock noise partial kick hit hat crash bass pluck pad bell ringing ringer master mastering filter tuning biquad burst thump slide swish scrape metal room reverberator sliding swishing scraping thumping filtered_noise strike gains delay comb allpass mixdown stretch].each { require_relative "foley/#{it}" }

module Foley
  def self.hertz(note) = 440.0 * (2 ** ((note - 69) / 12.0)) #: Float
end
