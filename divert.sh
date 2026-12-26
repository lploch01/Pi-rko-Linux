# Sourced by branding.sh and desktop.sh.
# piorko_keep [--copy] FILE...: Piórko replaces these Debian files. dpkg-divert
# moves Debian's version to /usr/share/piorko/debian/FILE, where package
# updates write from then on, so an update does not bring it back. With
# --copy, FILE starts as a copy of Debian's version, for scripts that edit it.
# Paths are inside $root when it is set.
piorko_keep() {
    local copy= f to
    if [[ ${1-} == --copy ]]; then copy=1; shift; fi
    for f; do
        to=/usr/share/piorko/debian$f
        [[ $(dpkg-divert --root "${root:-/}" --truename "$f") != "$to" ]] || continue
        mkdir -p "${root-}${to%/*}"
        # --no-rename: dpkg warns that renaming a file of an Essential package
        # (base-files) leaves a moment without it.
        dpkg-divert --root "${root:-/}" --local --no-rename --divert "$to" --add "$f" >/dev/null
        [[ -e ${root-}$f ]] || continue
        if [[ -n $copy ]]; then cp -a "${root-}$f" "${root-}$to"; else mv "${root-}$f" "${root-}$to"; fi
    done
}
