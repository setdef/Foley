# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Foley
  class Pad < Data.define(:pitches, :detune, :chorus, :attack, :release, :length)
    include Timed

    def level(time) = pitches.sum { voices(it, time) } * envelope(time)

    private def voices(pitch, time) = Curve.sine(pitch, time) + twin(pitch, time)

    private def twin(pitch, time) = chorus * Math.sin(detuned(pitch) * time)

    private def detuned(pitch) = Curve::TURN * pitch * detune

    private def envelope(time) = Curve.rise(time, attack) * Curve.release(time, length, release)
  end
end
