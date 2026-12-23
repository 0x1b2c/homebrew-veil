cask "veil-default-editor" do
  version "0.9.0"
  sha256 "9635b465097fb3e6f2ee20e3182218cb0bf6a821cec8f7bafb8fbbe0668c17af"

  url "https://github.com/0x1b2c/Veil/releases/download/v#{version}/Veil-default-editor.zip"
  name "Veil"
  desc "A Neovim GUI built for efficiency, not for cool (claims file associations)"
  homepage "https://github.com/0x1b2c/Veil"

  conflicts_with cask: "veil"

  depends_on macos: :sonoma

  app "Veil.app"

  binary "#{appdir}/Veil.app/Contents/bin/veil"

  postflight_steps do
    run "/usr/bin/xattr", args: ["-cr", "{{appdir}}/Veil.app"]

    # `binary` aborts the install when a name is already taken, and MacVim
    # commonly owns gvim and gvimdiff, so link them defensively instead: a
    # name held by anything other than our own link is left untouched. The
    # removal comes first so that reinstalling refreshes our link rather
    # than reading as a foreign binary.
    remove "bin/gvim",
           base:                    :homebrew_prefix,
           symlink_target_contains: "/Veil.app/Contents/bin/gvim"
    unless_path_exists "bin/gvim", base: :homebrew_prefix do
      symlink "Veil.app/Contents/bin/gvim", "bin/gvim",
              source_base:         :appdir,
              target_base:         :homebrew_prefix,
              remove_on_uninstall: true
    end

    remove "bin/gvimdiff",
           base:                    :homebrew_prefix,
           symlink_target_contains: "/Veil.app/Contents/bin/gvimdiff"
    unless_path_exists "bin/gvimdiff", base: :homebrew_prefix do
      symlink "Veil.app/Contents/bin/gvimdiff", "bin/gvimdiff",
              source_base:         :appdir,
              target_base:         :homebrew_prefix,
              remove_on_uninstall: true
    end
  end

  zap trash: [
    "~/Library/Preferences/org.1b2c.Veil.plist",
  ]

  caveats <<~EOS
    Veil links gvim and gvimdiff into #{HOMEBREW_PREFIX}/bin. A name already
    owned by another program (typically MacVim) is left untouched; to point it
    at Veil instead:
      ln -sf #{appdir}/Veil.app/Contents/bin/gvim #{HOMEBREW_PREFIX}/bin/gvim
      ln -sf #{appdir}/Veil.app/Contents/bin/gvimdiff #{HOMEBREW_PREFIX}/bin/gvimdiff
  EOS
end
