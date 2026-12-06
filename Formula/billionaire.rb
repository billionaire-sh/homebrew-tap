# typed: false
# frozen_string_literal: true
#
# This is a TEMPLATE. The five `__…__` tokens below are substituted by
# `apps/billionaire/cli/scripts/release.sh` on every release:
#
#   1.3.1              ← `version` field of apps/billionaire/cli/package.json
#   898882147b157610ddb101f89828af083e4ed3c14d1a4f5cc61e10f2acba3470     ← sha256 of billionaire-darwin-arm64.tar.gz
#   27be4a7a99d8c8daf84b1cab17b124c15eb85dc4ceda6df819962b55c7319aa4       ← sha256 of billionaire-darwin-x64.tar.gz
#   e45a15040a0d444d69a508ddeb9c09235df7b1faa0108e6eef720f8f46b71464      ← sha256 of billionaire-linux-arm64.tar.gz
#   f2a24dca20ebf9e5b83cf6eb6906fa3808779609f9a40d1f746c775dd7f42368        ← sha256 of billionaire-linux-x64.tar.gz
#
# The substituted file is committed to `github.com/billionaire-sh/homebrew-tap`.
# Hand-edits to this template are overwritten on every release; the
# rendered formula in the tap repo carries the real values.
class Billionaire < Formula
  desc "Agent-friendly command-line interface for the billionaire platform"
  homepage "https://github.com/billionaire-sh/cli"
  version "1.3.1"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/billionaire-sh/cli/releases/download/v#{version}/billionaire-darwin-arm64.tar.gz"
      sha256 "898882147b157610ddb101f89828af083e4ed3c14d1a4f5cc61e10f2acba3470"
    end
    on_intel do
      url "https://github.com/billionaire-sh/cli/releases/download/v#{version}/billionaire-darwin-x64.tar.gz"
      sha256 "27be4a7a99d8c8daf84b1cab17b124c15eb85dc4ceda6df819962b55c7319aa4"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/billionaire-sh/cli/releases/download/v#{version}/billionaire-linux-arm64.tar.gz"
      sha256 "e45a15040a0d444d69a508ddeb9c09235df7b1faa0108e6eef720f8f46b71464"
    end
    on_intel do
      url "https://github.com/billionaire-sh/cli/releases/download/v#{version}/billionaire-linux-x64.tar.gz"
      sha256 "f2a24dca20ebf9e5b83cf6eb6906fa3808779609f9a40d1f746c775dd7f42368"
    end
  end

  def install
    # The Bun-compiled standalone embeds the Bun runtime, which prints
    # `warn: CPU lacks AVX support, strange crashes may occur. Reinstall
    # Bun or use *-baseline build:` to stderr on every invocation when
    # the host CPU lacks AVX. The advice in that warning ("use *-baseline
    # build") is a dead end: the official `bun-darwin-x64-baseline` /
    # `bun-linux-x64-baseline` runtimes ALSO emit the same warning, and
    # `bun build --compile --target=*-baseline` produces a binary that
    # warns identically. Treat the warning as non-actionable Bun noise
    # and filter the two lines (warning + URL) at the wrapper level so
    # `billionaire …` looks like any other CLI.
    #
    # The wrapper preserves stdout, exit code, signal handling, and
    # argv quoting; it only mutates stderr by dropping the two known
    # AVX lines.
    libexec.install "billionaire" => "billionaire-bin"
    (bin/"billionaire").write <<~SH
      #!/bin/bash
      exec "#{libexec}/billionaire-bin" "$@" \\
        2> >(grep -v -E '^warn: CPU lacks AVX support|^  https://github\\.com/oven-sh/bun/releases/download/.*-baseline\\.zip' >&2)
    SH
    chmod 0755, bin/"billionaire"
  end

  test do
    # The version check also exercises the wrapper — if the wrapper is
    # broken, this test fails before we ship the formula.
    assert_match version.to_s, shell_output("#{bin}/billionaire --version")
  end
end
