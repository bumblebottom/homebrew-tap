class Tessel < Formula
  desc "Hyprland-style tiling window manager for macOS"
  homepage "https://github.com/bumblebottom/Tessel-tiling"
  url "https://github.com/bumblebottom/Tessel-tiling/archive/refs/tags/v2.0.0.tar.gz"
  sha256 "5c42ecf241b0a6aea650c6fb487f91f2b53e16c1ae25ca476ceae9ef762d1e79"
  license "MIT"
  head "https://github.com/bumblebottom/Tessel-tiling.git", branch: "main"

  depends_on "rust" => :build
  depends_on "felixkratz/formulae/borders"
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

    pkgshare.install "io.github.bumblebottom.tessel.plist", "config/tesselrc.example"
    (pkgshare/"contrib").install Dir["contrib/*"]
  end

  def caveats
    <<~EOS
      Finish the install (puts Tessel.app in /Applications and starts tessel at login):
        tessel setup

      Then allow Tessel in System Settings > Privacy & Security > Accessibility,
      and run `tessel tour` for a walk-through.

      Window borders come from JankyBorders, installed with tessel:
        brew services start borders

      After `brew upgrade tessel`, run `tessel setup` again to restart the new version.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tessel --version")
    assert_match "would:", shell_output("#{bin}/tessel setup --dry-run")
  end
end
