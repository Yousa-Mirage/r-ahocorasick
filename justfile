export LANG := "en_US.UTF-8"
export LC_ALL := "en_US.UTF-8"

alias fmt := format
alias lint := check
alias doc := build

default:
    @just --list

format:
    @air format .
    @cargo fmt --manifest-path src/rust/Cargo.toml
    @echo "✅ All files formatted!"

check:
    @jarl check .
    @Rscript -e "devtools::spell_check()"
    @cargo clippy --manifest-path src/rust/Cargo.toml -- -D warnings
    @echo "✅ All checks passed!"

clean:
    cargo clean --manifest-path src/rust/Cargo.toml
    @echo "✅ Cleaned up!"

build:
    @cd src && cargo run --quiet --manifest-path rust/Cargo.toml --bin document
    @Rscript -e "devtools::document()"
    @echo "✅ Package built successfully!"

test:
    @Rscript -e "devtools::test(reporter = 'summary')"
    @cargo test --quiet --manifest-path src/rust/Cargo.toml
    @echo "🎉 All tests passed!"

site:
    @Rscript tools/build-site.R
    @echo "✅ Site built successfully!"
    @open docs/index.html || true

pkg-build:
    Rscript -e "devtools::build(path = '.')"
    @echo "✅ Package built successfully!"

pkg-check:
    Rscript -e 'devtools::check(document = FALSE, remote = TRUE, error_on = "warning")'

update-wordlist:
    Rscript -e "spelling::update_wordlist(confirm = FALSE)"

vendor:
    COPYFILE_DISABLE=1 Rscript -e "rextendr::vendor_crates()"
    @Rscript -e 'files <- utils::untar("src/rust/vendor.tar.xz", list = TRUE, tar = "internal"); bad <- grep("(^|/)[.]_", files, value = TRUE); if (length(bad)) stop(length(bad), " AppleDouble files in src/rust/vendor.tar.xz", call. = FALSE)'
    @echo "✅ Crates vendored!"
