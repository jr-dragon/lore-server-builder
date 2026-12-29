#!/usr/bin/env bash
set -euo pipefail

image=${1:?expected a GHCR image name}
version='^v?[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?(\+[0-9A-Za-z.-]+)?$'

plan_image() {
  local tag=$1 sha=$2 metadata published
  if metadata=$(docker buildx imagetools inspect "$image:$tag" --format '{{json .Image}}' 2>&1); then
    published=$(jq -r '.config.Labels["org.opencontainers.image.revision"] // empty' <<< "$metadata")
    if [[ "$published" == "$sha" ]]; then
      echo "Up to date: $image:$tag" >&2
      return
    fi
  else
    # A missing manifest needs a build. Fail on outages and permission errors.
    case "$metadata" in
      *"not found"*|*"404 Not Found"*|*"manifest unknown"*) ;;
      *) echo "$metadata" >&2; return 1 ;;
    esac
  fi

  echo "Build: $image:$tag ($sha)" >&2
  jq -cn --arg tag "$tag" --arg sha "$sha" '{tag: $tag, sha: $sha}'
}

{
  head=$(git -C lore rev-parse --verify HEAD)
  plan_image latest "$head"
  git -C lore tag --sort=-version:refname | while IFS= read -r tag; do
    [[ "$tag" =~ $version ]] || continue
    # Peel annotated tags so the matrix always pins the source commit.
    sha=$(git -C lore rev-parse --verify "refs/tags/$tag^{commit}")
    plan_image "${tag//+/_}" "$sha"
  done
} | jq -cs .
