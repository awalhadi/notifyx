#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"
scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT

archive="$(npm pack --pack-destination "$scratch" --silent)"
cd "$scratch"
printf '{"private":true}\n' > package.json
npm install --ignore-scripts --no-audit --no-fund "./$archive"

node --input-type=module -e 'import NotifyX from "notifyx"; if (typeof NotifyX.stream !== "function") process.exit(1)'
node -e 'const NotifyX = require("notifyx"); if (typeof (NotifyX.default ?? NotifyX).stream !== "function") process.exit(1); require("node:fs").accessSync(require.resolve("notifyx/style.css"));'
cat > consumer.mts <<'TS'
import NotifyX, { type StreamController } from "notifyx";

const stream: StreamController = NotifyX.stream({ loadingMessage: "Working…" });
stream.set("Halfway done");
stream.success("Done");
TS
"$root/node_modules/.bin/tsc" --strict --noEmit --module nodenext consumer.mts

cat > index.html <<'HTML'
<script type="module" src="/main.js"></script>
HTML
echo 'import "notifyx/style.css";' > main.js
"$root/node_modules/.bin/vite" build
find dist -name '*.css' | grep -q .
