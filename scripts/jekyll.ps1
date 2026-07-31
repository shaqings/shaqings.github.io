param(
    [ValidateSet("install", "lock", "build", "serve", "clean")]
    [string]$Command = "serve",
    [int]$Port = 4000
)

$ErrorActionPreference = "Stop"
$projectRoot = Split-Path -Parent $PSScriptRoot
$portableDevkit = Join-Path $projectRoot ".tools\rubydevkit\bin"
$portableJruby = Join-Path $projectRoot ".tools\jruby\jruby-9.4.15.0\bin"
$portableRuby = Join-Path $projectRoot ".tools\ruby\rubyinstaller-3.3.12-1-x64\bin"
$bundle = Get-Command bundle -ErrorAction SilentlyContinue

if (Test-Path -LiteralPath (Join-Path $portableDevkit "bundle.bat")) {
    $rubyBin = $portableDevkit
    $rubyExecutable = Join-Path $portableDevkit "ruby.exe"
    $bundleExecutable = Join-Path $portableDevkit "bundle.bat"
    $msysRoot = Join-Path $projectRoot ".tools\rubydevkit\msys64"
}
elseif (Test-Path -LiteralPath (Join-Path $portableJruby "bundle.bat")) {
    $rubyBin = $portableJruby
    $rubyExecutable = Join-Path $portableJruby "jruby.bat"
    $bundleExecutable = Join-Path $portableJruby "bundle.bat"
}
elseif (Test-Path -LiteralPath (Join-Path $portableRuby "bundle.bat")) {
    $rubyBin = $portableRuby
    $rubyExecutable = Join-Path $portableRuby "ruby.exe"
    $bundleExecutable = Join-Path $portableRuby "bundle.bat"
}
elseif ($bundle) {
    $rubyBin = Split-Path -Parent $bundle.Source
    $rubyExecutable = (Get-Command ruby -ErrorAction Stop).Source
    $bundleExecutable = $bundle.Source
}
else {
    throw "Ruby and Bundler were not found. Install Ruby 3.2 or newer first."
}

$defaultGemPath = & $rubyExecutable -e "print Gem.default_dir"
$pathParts = @($rubyBin)
if ($msysRoot) {
    $pathParts += (Join-Path $msysRoot "ucrt64\bin")
    $pathParts += (Join-Path $msysRoot "usr\bin")
    $pathParts += (Join-Path $env:SystemRoot "System32")
    $pathParts += $env:SystemRoot
    $env:RI_DEVKIT = $msysRoot
    $env:MSYSTEM = "UCRT64"
    $env:PKG_CONFIG_PATH = "/ucrt64/lib/pkgconfig:/ucrt64/share/pkgconfig"
    $env:ACLOCAL_PATH = "/ucrt64/share/aclocal:/usr/share/aclocal"
    $env:MINGW_PACKAGE_PREFIX = "mingw-w64-ucrt-x86_64"
    $env:MINGW_CHOST = "x86_64-w64-mingw32"
    $env:MINGW_PREFIX = "/ucrt64"
    $env:MSYSTEM_PREFIX = "/ucrt64"
    $env:MSYSTEM_CARCH = "x86_64"
    $env:MSYSTEM_CHOST = "x86_64-w64-mingw32"
    $env:LANG = "en_US.UTF-8"
    $env:PATH = $pathParts -join ";"
}
else {
    $env:PATH = "$($pathParts -join ';');${env:PATH}"
}
$env:GEM_HOME = Join-Path $projectRoot ".bundle\gems"
$env:GEM_PATH = "$($env:GEM_HOME);$defaultGemPath"
$env:BUNDLE_PATH = Join-Path $projectRoot "vendor\bundle"
$env:BUNDLE_APP_CONFIG = Join-Path $projectRoot ".bundle"
$env:BUNDLE_USER_HOME = Join-Path $projectRoot ".bundle\user"
$env:BUNDLE_USER_CACHE = Join-Path $projectRoot ".bundle\cache"
$env:GEMRC = Join-Path $projectRoot ".bundle\gemrc"
$env:BUNDLER_ORIG_PATH = $env:PATH
$env:BUNDLER_ORIG_GEM_HOME = $env:GEM_HOME
$env:BUNDLER_ORIG_GEM_PATH = $env:GEM_PATH
New-Item -ItemType Directory -Force -Path $env:BUNDLE_USER_HOME, $env:BUNDLE_USER_CACHE | Out-Null

Push-Location $projectRoot
try {
    switch ($Command) {
        "install" {
            & $bundleExecutable config set --local path "vendor/bundle"
            & $bundleExecutable install
        }
        "lock" {
            & $bundleExecutable lock --add-platform ruby
            if ($LASTEXITCODE -eq 0) {
                & $bundleExecutable lock --add-platform x86_64-linux
            }
        }
        "build" {
            & $bundleExecutable exec $rubyExecutable -S jekyll build --trace
        }
        "serve" {
            & $bundleExecutable exec $rubyExecutable -S jekyll serve --livereload --host 127.0.0.1 --port $Port
        }
        "clean" {
            & $bundleExecutable exec $rubyExecutable -S jekyll clean
        }
    }

    if ($LASTEXITCODE -ne 0) {
        throw "Jekyll command failed with exit code $LASTEXITCODE."
    }
}
finally {
    Pop-Location
}
