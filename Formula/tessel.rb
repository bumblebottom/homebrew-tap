class Tessel < Formula
  desc "Hyprland-style tiling window manager for macOS"
  homepage "https://github.com/bumblebottom/Tessel-tiling"
  url "https://github.com/bumblebottom/Tessel-tiling/archive/refs/tags/v2.2.1.tar.gz"
  sha256 "5e66d439b86519b095deaa89a9d56cb2888b676e54fbd3609d8811243500f261"
  license "MIT"
  head "https://github.com/bumblebottom/Tessel-tiling.git", branch: "main"

  bottle do
    root_url "https://github.com/bumblebottom/homebrew-tap/releases/download/tessel-2.2.1"
    sha256 arm64_sequoia: "c14e5e03c701db3bf82b2458f400505f20471f327c1a320da0d43e82c579fc44"
  end

  depends_on "rust" => :build
  depends_on :macos

  def install
    system "cargo", "install", *std_cargo_args
    system ENV.cc, "-O2", "-o", bin/"lockscreen", "tools/lockscreen.c"

    # the launcher app `tessel setup` copies to /Applications
    app = pkgshare/"Tessel.app/Contents"
    (app/"MacOS").mkpath
    system ENV.cc, "-O2", "-framework", "ApplicationServices",
           "-o", app/"MacOS/tessel", "launcher/launcher.c"
    cp "Info.plist", app/"Info.plist"

    # TesselBar: workspace numbers and the layout icon in the menu bar
    bar = pkgshare/"TesselBar.app/Contents"
    (bar/"MacOS").mkpath
    system "swiftc", "-O", "bar/main.swift", "-o", bar/"MacOS/TesselBar"
    cp "bar/Info.plist", bar/"Info.plist"

    pkgshare.install "io.github.bumblebottom.tessel.plist", "io.github.bumblebottom.tessel.bar.plist",
                     "config/tesselrc.example"
    (pkgshare/"contrib").install Dir["contrib/*"]
  end

  def caveats
    <<~EOS
      Finish the install (puts Tessel.app and TesselBar.app in /Applications and starts
      them at login):
        tessel setup

      Then allow Tessel in System Settings > Privacy & Security > Accessibility,
      and run `tessel tour` for a walk-through.

      Optional, for window borders (JankyBorders):
        brew install felixkratz/formulae/borders
        brew services start borders

      After `brew upgrade tessel`, run `tessel setup` again to restart the new version.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tessel --version")
    assert_match "would:", shell_output("#{bin}/tessel setup --dry-run")
  end
end
