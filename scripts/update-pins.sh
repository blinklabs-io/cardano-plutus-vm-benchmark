#!/bin/bash
# Move every VM pin in pins.env to the newest upstream source.
#
# This benchmark tracks the latest code of each VM, not its latest stable
# release:
#   - a VM built from git is pinned to the newest commit on its default branch;
#   - a VM used through a package registry (amaru-uplc on crates.io,
#     plutus-machine on npm) is pinned to its newest published version,
#     pre-releases included, and its adapter lockfile is regenerated.
#
# Pins stay exact (full commit SHAs, exact package versions), so a run is
# still reproducible from the pins.env committed with it. Toolchain versions are
# not changed, except Blood, which follows the pinned nash revision. Run from
# the repository root; needs git, curl, python3 and docker (for the Cargo and
# npm lockfiles).
set -euo pipefail

ENV_FILE="pins.env"
[[ -f "$ENV_FILE" && -f Dockerfile ]] || { echo "$ENV_FILE or Dockerfile not found; run from the repository root" >&2; exit 1; }

env_get() { sed -n "s/^$1=//p" "$ENV_FILE" | head -1; }

env_set() {
    local key="$1" value="$2"
    if grep -q "^${key}=" "$ENV_FILE"; then
        sed -i "s|^${key}=.*|${key}=${value}|" "$ENV_FILE"
    else
        echo "${key}=${value}" >> "$ENV_FILE"
    fi
}

# Replace the comment line directly above KEY= (the human-readable label).
env_comment() {
    local key="$1" comment="$2"
    python3 - "$ENV_FILE" "$key" "$comment" <<'EOF'
import sys
path, key, comment = sys.argv[1:]
lines = open(path).read().split("\n")
for i, line in enumerate(lines):
    if line.startswith(key + "="):
        if i > 0 and lines[i - 1].startswith("#"):
            lines[i - 1] = "# " + comment
        else:
            lines.insert(i, "# " + comment)
        break
open(path, "w").write("\n".join(lines))
EOF
}

# Blood toolchain: the release nash's own CI builds with at the given nash
# commit, and the SHA-256 of its Linux x86-64 tarball (the Dockerfile verifies
# it). Runs before NASH_SHA is written, so a failure leaves the nash and Blood
# pins as they were.
update_blood() {
    local nash_sha="$1" nash_ci blood blood_sha
    nash_ci=$(curl -fsSL "https://raw.githubusercontent.com/orbistry/nash/${nash_sha}/.github/workflows/ci.yml") ||
        { echo "BLOOD: cannot fetch nash CI at ${nash_sha}" >&2; exit 1; }
    blood=$(printf '%s\n' "$nash_ci" | sed -n 's/^ *BLOOD_VERSION: "\([^"]*\)".*/\1/p' | head -1)
    [[ -n "$blood" ]] || { echo "BLOOD: no BLOOD_VERSION in nash CI at ${nash_sha}" >&2; exit 1; }
    blood_sha=$(curl -fsSL "https://github.com/anomalyco/blood/releases/download/v${blood}/blood-${blood}-linux-x86_64.tar.gz" | sha256sum | cut -d' ' -f1)
    env_set BLOOD_VERSION "$blood"
    env_set BLOOD_SHA256 "$blood_sha"
    echo "BLOOD: ${blood} ${blood_sha}"
}

# Git-sourced VMs: <env prefix>
GIT_VMS=(CHRYSALIS AIKEN PLUTIGO BLAZE PLUTUZ OPSHIN HASKELL SCALUS JULC BEAN NASH LLVM_UPLC)

for vm in "${GIT_VMS[@]}"; do
    repo=$(env_get "${vm}_REPO")
    old=$(env_get "${vm}_SHA")
    sha=$(git ls-remote "$repo" HEAD | cut -f1)
    [[ -n "$sha" ]] || { echo "${vm}: cannot resolve HEAD of $repo" >&2; exit 1; }
    branch=$(git ls-remote --symref "$repo" HEAD | sed -n 's|^ref: refs/heads/\([^[:space:]]*\).*|\1|p')
    # Label the pin by its tag when the head is tagged, otherwise by branch
    # and commit. (git describe would name the nearest ancestor tag, which in
    # monorepos and release-branch workflows is often another package's or an
    # older release's.)
    tag=$(git ls-remote --tags "$repo" | awk -v s="$sha" '$1 == s && !found { sub("refs/tags/", "", $2); sub("\\^\\{\\}$", "", $2); print $2; found = 1 }')
    label="${tag:-${branch}@${sha:0:7}}"
    if [[ "$vm" == NASH ]]; then
        update_blood "$sha"
    fi
    env_set "${vm}_SHA" "$sha"
    env_set "${vm}_VERSION" "$label"
    if [[ "$vm" == AIKEN && "$old" != "$sha" ]]; then
        docker run --rm -u "$(id -u):$(id -g)" \
            -e CARGO_HOME=/tmp/cargo -e RUSTUP_TOOLCHAIN=stable \
            -e AIKEN_ARCHIVE="${repo%.git}/archive/${sha}.tar.gz" \
            -v "$PWD/harness/aiken:/tmp/bench" -w /tmp \
            "rust:$(env_get AIKEN_RUST_VERSION)-bookworm" \
            bash -euo pipefail -c '
                mkdir aiken
                curl -fL "$AIKEN_ARCHIVE" | tar -xz --strip-components=1 -C aiken
                cp aiken/Cargo.lock bench/Cargo.lock
                cd bench
                cargo metadata --format-version 1 > /dev/null
                cargo metadata --locked --format-version 1 > /dev/null
            '
    fi
    env_comment "${vm}_SHA" "${branch} head on $(date -u +%F)"
    if [[ "$old" == "$sha" ]]; then
        echo "${vm}: unchanged ${label}"
    else
        echo "${vm}: ${old:0:12} -> ${sha:0:12} ${label}"
    fi
done

# amaru-uplc: newest crates.io version, pre-releases included.
amaru=$(curl -fsSL -A "cardano-plutus-vm-benchmark update-pins" \
    https://crates.io/api/v1/crates/amaru-uplc |
    python3 -c 'import json,sys; print(json.load(sys.stdin)["crate"]["max_version"])')
if [[ "$amaru" != "$(env_get AMARU_UPLC_VERSION)" ]]; then
    sed -i -E "s/^(amaru-(uplc|kernel) = [^\"]*\")=[^\"]+\"/\1=${amaru}\"/" harness/amaru-uplc/Cargo.toml
    docker run --rm -u "$(id -u):$(id -g)" -e CARGO_HOME=/tmp/cargo -e RUSTUP_TOOLCHAIN=stable \
        -v "$PWD/harness/amaru-uplc:/w" -w /w "rust:$(env_get AMARU_UPLC_RUST_VERSION)-bookworm" \
        cargo update -p amaru-uplc -p amaru-kernel
fi
env_set AMARU_UPLC_VERSION "$amaru"
env_set AMARU_UPLC_REPO "https://crates.io/crates/amaru-uplc/${amaru}"
env_comment AMARU_UPLC_REPO "newest crates.io release (${amaru})"
echo "AMARU_UPLC: ${amaru}"

# plutus-machine: newest npm version by publish time, pre-releases included.
pm=$(curl -fsSL https://registry.npmjs.org/@harmoniclabs/plutus-machine |
    python3 -c 'import json,sys; t=json.load(sys.stdin)["time"]; t.pop("created",None); t.pop("modified",None); print(max(t, key=t.get))')
if [[ "$pm" != "$(env_get PLUTUS_MACHINE_VERSION)" ]]; then
    sed -i -E "s|(\"@harmoniclabs/plutus-machine\": )\"[^\"]+\"|\1\"${pm}\"|" harness/plutus-machine/package.json
    # The harness depends directly on some of plutus-machine's peers (the
    # UPLC decoder). Move each to the newest version the new peer range
    # accepts, or npm cannot resolve the tree.
    docker run --rm -i -u "$(id -u):$(id -g)" -e npm_config_cache=/tmp/npm -e PM="$pm" \
        -v "$PWD/harness/plutus-machine:/w" -w /w "node:$(env_get NODE_MAJOR)-bookworm" \
        bash -euo pipefail -s <<'EOF'
node <<'JS'
const fs = require("fs");
const { execFileSync } = require("child_process");
const view = (...args) => JSON.parse(
    execFileSync("npm", ["view", ...args, "--json"], { encoding: "utf8" }).trim() || "null"
);
const compareVersions = (left, right) => {
    const parts = version => {
        const [release, ...prerelease] = version.split("+")[0].split("-");
        return [release.split("."), prerelease.length ? prerelease.join("-").split(".") : null];
    };
    const compareNumber = (a, b) => BigInt(a) < BigInt(b) ? -1 : BigInt(a) > BigInt(b) ? 1 : 0;
    const [a, ap] = parts(left);
    const [b, bp] = parts(right);
    for (let i = 0; i < 3; i++) {
        const order = compareNumber(a[i], b[i]);
        if (order) return order;
    }
    if (!ap || !bp) return ap ? -1 : bp ? 1 : 0;
    for (let i = 0; i < Math.max(ap.length, bp.length); i++) {
        if (i === ap.length) return -1;
        if (i === bp.length) return 1;
        if (ap[i] === bp[i]) continue;
        const an = /^[0-9]+$/.test(ap[i]);
        const bn = /^[0-9]+$/.test(bp[i]);
        if (an && bn) return compareNumber(ap[i], bp[i]);
        if (an !== bn) return an ? -1 : 1;
        return ap[i] < bp[i] ? -1 : 1;
    }
    return 0;
};
const peers = view(`@harmoniclabs/plutus-machine@${process.env.PM}`, "peerDependencies") || {};
const pkg = JSON.parse(fs.readFileSync("package.json", "utf8"));
for (const [dep, range] of Object.entries(peers)) {
    if (!(dep in pkg.dependencies)) continue;
    const versions = [].concat(view(`${dep}@${range}`, "version") || []);
    if (versions.length === 0) throw new Error(`no ${dep} version matches ${range}`);
    const newest = versions.reduce((best, version) => compareVersions(version, best) > 0 ? version : best);
    if (pkg.dependencies[dep] !== newest) {
        console.log(`${dep}: ${pkg.dependencies[dep]} -> ${newest}`);
        pkg.dependencies[dep] = newest;
    }
}
fs.writeFileSync("package.json", JSON.stringify(pkg, null, 2) + "\n");
JS
npm install --package-lock-only --ignore-scripts --no-audit --no-fund
EOF
fi
env_set PLUTUS_MACHINE_VERSION "$pm"
env_set PLUTUS_MACHINE_REPO "https://www.npmjs.com/package/@harmoniclabs/plutus-machine/v/${pm}"
env_comment PLUTUS_MACHINE_REPO "newest npm release (${pm})"
echo "PLUTUS_MACHINE: ${pm}"

echo
echo "Updated ${ENV_FILE}. Rebuild the benchmark image to use the new pins."
