set shell := ["bash", "-euo", "pipefail", "-c"]

# List the recipes.
default:
    @just --list

# Run every check CI runs.
ci: fmt-check nixfmt-check editorconfig spelling clippy test clippy-anywhere test-anywhere doc unused audit package clippy-fips test-fips

# Format the Rust and Nix sources in place.
fmt:
    cargo fmt
    git ls-files '*.nix' | xargs nixfmt

# Check the Rust formatting.
fmt-check:
    cargo fmt --check

# Check the Nix formatting.
nixfmt-check:
    git ls-files '*.nix' | xargs nixfmt --check

# Check the tree against .editorconfig.
editorconfig:
    git ls-files | xargs eclint

# Check the spelling.
spelling:
    typos

# Lint with Clippy.
clippy:
    cargo clippy --all-targets --locked -- --deny warnings

# Run the tests.
test:
    cargo test --locked

# Lint the build with the ECS Anywhere lookup with Clippy.
clippy-anywhere:
    cargo clippy --all-targets --locked --features anywhere -- --deny warnings

# Run the tests with the ECS Anywhere lookup.
test-anywhere:
    cargo test --locked --features anywhere

# Lint the FIPS build with Clippy.
clippy-fips:
    cargo clippy --all-targets --locked --features anywhere,fips -- --deny warnings

# Run the tests on FIPS-validated crypto.
test-fips:
    cargo test --locked --features anywhere,fips

# Build the documentation.
doc:
    RUSTDOCFLAGS="--deny warnings" cargo doc --no-deps --locked

# Report dependencies nothing uses.
unused:
    cargo machete

# Check the dependencies for security advisories.
audit:
    cargo audit --deny warnings

# Package the crate the way crates.io will.
package:
    cargo publish --dry-run --locked

# Publish the crate to crates.io.
publish:
    cargo publish --locked
