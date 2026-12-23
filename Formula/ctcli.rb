# Formula for the public tap cathedralai/homebrew-tap:
#   brew install cathedralai/tap/ctcli
# The wheel is pure Python. It needs cryptography: since 0.6.0 commands and
# files are sealed to the attested guest by default (AB#800), and offline
# receipt verify uses it too. brew's cryptography bottle does not build for
# 3.13, so this formula uses python@3.14 and installs cryptography into
# libexec next to the wheel (AB#557).
# On each release, update url and sha256 to the new wheel and its .sha256.
class Ctcli < Formula
  desc "Command-line client for Cathedral sandboxes, Boxes and Workers"
  homepage "https://cathedral.computer"
  url "https://cathedral.computer/ctcli/ctcli-0.7.0-py3-none-any.whl"
  sha256 "8859ed2d78f0b7b3034658f4c83821382533a90409cfc1312c7b821939d672ef"

  depends_on "python@3.14"

  def install
    python = formula_opt_bin("python@3.14")/"python3.14"
    # Homebrew keeps a .whl as one file; a wheel is a zip of the package.
    system python, "-m", "zipfile", "-e", "ctcli-#{version}-py3-none-any.whl", libexec
    # cryptography from PyPI: sealed exec and files (AB#800) and receipt verify (AB#557).
    system python, "-m", "pip", "install", "--upgrade", "-t", libexec, "cryptography>=42"
    (bin/"ctcli").write_env_script python, "-m ctcli", PYTHONPATH: libexec
    # Same client under its second name, as in the wheel since 0.7.0.
    (bin/"cathedral").write_env_script python, "-m ctcli", PYTHONPATH: libexec
  end

  test do
    assert_match "ctcli #{version}", shell_output("#{bin}/ctcli --version")
    assert_match "ctcli #{version}", shell_output("#{bin}/cathedral --version")
    output = shell_output("#{bin}/ctcli --json sandbox catalog", 1)
    assert_match "auth_required", output
    system formula_opt_bin("python@3.14")/"python3.14", "-c",
           "import sys; sys.path.insert(0, '#{libexec}'); import cryptography; import ctcli"
  end
end
