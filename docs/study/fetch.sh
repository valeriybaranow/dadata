#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/symfony"
for file in service_container/compiler_passes.rst components/http_kernel.rst LICENSE.md page_creation.rst service_container.rst doctrine.rst testing.rst console.rst messenger.rst http_client.rst rate_limiter.rst deployment.rst; do
  name=${file##*/}
  curl -fsSL --max-time 30 --retry 2 "https://raw.githubusercontent.com/symfony/symfony-docs/8.2/$file" -o "$name.part"
  mv "$name.part" "$name"
done
sha256sum LICENSE.md *.rst > SHA256SUMS
