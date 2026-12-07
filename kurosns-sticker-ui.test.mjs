import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";

const html = readFileSync(new URL("./kuro-sns.html", import.meta.url), "utf8");

test("chat sticker button opens the sticker picker and sends the selected sticker", () => {
  assert.match(html, /\$\('#chatsticker'\)\.onclick=\(\)=>\{if\(!conv\)return;openKuroStickerPicker\(sticker=>sendChat\(\{sticker\}\)/);
  assert.match(html, /function openKuroStickerPicker\(onPick\)/);
});

test("incoming realtime chat messages render their sticker in the bubble", () => {
  const start = html.indexOf("function appendRealtimeChatMessage(event)");
  const end = html.indexOf("\nfunction ", start + 10);
  assert.notEqual(start, -1, "realtime chat renderer exists");
  assert.notEqual(end, -1, "realtime chat renderer has a boundary");
  assert.match(html.slice(start, end), /if\(m\.sticker\)appendKuroSticker\(bubble,m\.sticker,false\)/);
});
