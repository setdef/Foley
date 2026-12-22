# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# Renders one source's sounds, or only those named, and prints the SHA-256
# of each, by name, as JSON: ruby -I lib test/proofs/render.rb SOURCE
# [SOUND...] (Proof runs it).
require "digest"
require "json"
require "foley"

RubyVM::YJIT.enable if defined?(RubyVM::YJIT.enable)

source, *only = ARGV
require_relative source
proof = Object.const_get("#{source.split('_').map(&:capitalize).join}Proof")
print JSON.generate((only.empty? ? proof.names : only).to_h { [it, proof.digest(it)] })
