#!/usr/bin/env bash
# Manage the patched StarryOS source tree.
#
#   tgoskits.sh prepare   create or update $TGOS: the pinned commit plus patches/tgoskits/*.patch
#   tgoskits.sh export    write the commits made in $TGOS back to patches/tgoskits/
#   tgoskits.sh status    show the pin, the patch queue and the state of $TGOS
#
# The submodule third_party/tgoskits stays at the exact upstream commit. $TGOS is a git
# worktree of it, so patches never show up as a submodule change. To change the kernel,
# edit and commit in $TGOS, then run export and commit the patch files here.
set -euo pipefail
. "$(dirname "$0")/env.sh"
sub="$AAROHAN_ROOT/third_party/tgoskits"
queue="$AAROHAN_ROOT/patches/tgoskits"
shopt -s nullglob
patches=("$queue"/*.patch)

die() { echo "error: $*" >&2; exit 1; }
pin=$(git -C "$AAROHAN_ROOT" ls-files -s third_party/tgoskits | awk '$1 == "160000" {print $2}')
[ -n "$pin" ] || die "third_party/tgoskits is not a submodule of $AAROHAN_ROOT"
fingerprint() { { echo "$pin"; [ ${#patches[@]} -eq 0 ] || cat "${patches[@]}"; } | sha256sum | cut -d' ' -f1; }
stamp_file() { echo "$(git -C "$TGOS" rev-parse --absolute-git-dir)/aarohan-queue"; }
write_stamp() { echo "$(fingerprint) $(git -C "$TGOS" rev-parse HEAD)" > "$(stamp_file)"; }

require_clean() {
    [ -z "$(git -C "$TGOS" status --porcelain)" ] || die "$TGOS has uncommitted changes; commit or discard them first"
}

configure() {
    # Pin the rootfs registry. xtask reads this git-ignored file and would otherwise use a moving branch.
    mkdir -p "$TGOS/tmp/axbuild"
    printf 'registry = "%s"\ndownload_dir = "/tmp/tgosimages"\n' "$ROOTFS_REGISTRY" > "$TGOS/tmp/axbuild/.image.toml"
    # Install the nightly and components named by upstream's rust-toolchain.toml.
    (cd "$TGOS" && rustup toolchain install --no-self-update)
}

prepare() {
    if ! git -C "$sub" cat-file -e "$pin^{commit}" 2>/dev/null || [ ! -e "$sub/.git" ]; then
        git -C "$AAROHAN_ROOT" submodule update --init --depth 1 third_party/tgoskits
    fi
    if [ -e "$TGOS/.git" ]; then
        local old_fp= old_head= head
        [ ! -f "$(stamp_file)" ] || read -r old_fp old_head < "$(stamp_file)"
        head=$(git -C "$TGOS" rev-parse HEAD)
        if [ "$head" != "$old_head" ]; then
            die "$TGOS has commits that are not in the patch queue; run '$0 export' first"
        fi
        if [ "$old_fp" = "$(fingerprint)" ]; then
            echo "tgoskits up to date: $TGOS (${pin:0:12} + ${#patches[@]} patches)"
            configure
            return
        fi
        require_clean
        git -C "$TGOS" checkout -q --detach "$pin"
    else
        git -C "$sub" worktree prune
        git -C "$sub" worktree add --detach "$TGOS" "$pin"
    fi
    if [ ${#patches[@]} -gt 0 ]; then
        if ! git -C "$TGOS" -c user.name=aarohan -c user.email=aarohan@localhost \
                am --3way --committer-date-is-author-date "${patches[@]}"; then
            git -C "$TGOS" am --abort || true
            git -C "$TGOS" checkout -q --detach "$pin"
            echo "none $pin" > "$(stamp_file)"
            die "a patch does not apply to ${pin:0:12}; see the message above"
        fi
    fi
    write_stamp
    configure
    echo "tgoskits ready: $TGOS (${pin:0:12} + ${#patches[@]} patches)"
}

export_queue() {
    [ -e "$TGOS/.git" ] || die "$TGOS does not exist; run '$0 prepare' first"
    require_clean
    git -C "$TGOS" merge-base --is-ancestor "$pin" HEAD || die "$TGOS is not based on the pin ${pin:0:12}"
    rm -f "$queue"/*.patch
    git -C "$TGOS" format-patch -q --no-numbered --zero-commit --no-signature -o "$queue" "$pin..HEAD"
    patches=("$queue"/*.patch)
    write_stamp
    echo "exported ${#patches[@]} patches to $queue"
}

status() {
    echo "pin:     $pin"
    echo "patches: ${#patches[@]}"
    for p in "${patches[@]}"; do echo "  $(basename "$p")"; done
    if [ -e "$TGOS/.git" ]; then
        echo "tree:    $TGOS"
        git -C "$TGOS" log --oneline "$pin..HEAD" | sed 's/^/  /'
        git -C "$TGOS" status --short | head -n 20
    else
        echo "tree:    $TGOS (not prepared)"
    fi
}

case ${1:-} in
prepare) prepare ;;
export) export_queue ;;
status) status ;;
*) sed -n '2,11s/^# \{0,1\}//p' "$0"; exit 2 ;;
esac
