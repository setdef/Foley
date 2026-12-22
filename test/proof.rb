# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "json"
require "open3"

# One source's sounds, rendered with Foley in a separate Ruby, which runs with
# YJIT and without the coverage the tests run under, so that the proofs take
# seconds rather than minutes, and run at once. The Ruby starts when the proof
# is made, as each test file loads, and #digests waits for it.
class Proof
  # The platform whose digests a proof expects, since each platform's math
  # library rounds some results differently in the last place, and the
  # sources' own samples differ with it.
  PLATFORM = [Gem::Platform.local.cpu, Gem::Platform.local.os].join("-")

  # The proof of +source+'s sounds, or of only those named.
  def initialize(source, *only)
    lib = File.expand_path("../lib", __dir__)
    @run = Thread.new { Open3.capture3(Gem.ruby, "-I", lib, File.join(__dir__, "proofs", "render.rb"), source, *only) }
  end

  # The SHA-256 of each sound, by name.
  def digests
    out, errors, status = @run.value
    raise "The proof failed: #{errors}" unless status.success?

    JSON.parse(out)
  end
end
