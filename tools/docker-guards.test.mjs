import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import test from "node:test";

const read = (path) => readFileSync(new URL(`../${path}`, import.meta.url), "utf8");

test("the container never serves the Local Explorer", () => {
  assert.match(read("docker/entrypoint.sh"), /^export X_LOCAL_EXPLORER=false$/m);
});

test("an unreadable import file stops the import instead of being deleted", () => {
  assert.match(read("docker/import-settings.sh"), /! -r "\$\{file\}"/);
});

// En osatt variabel får sitt standardvärde bara i skalet och når appen först när den exporteras.
test("the Turnstile default reaches the app even when the variable is unset", () => {
  assert.match(read("docker/entrypoint.sh"), /^export .*\bTURNSTILE_SECRET\b/m);
});
