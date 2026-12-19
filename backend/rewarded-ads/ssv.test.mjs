import test from "node:test";
import assert from "node:assert/strict";
import { generateKeyPairSync, sign } from "node:crypto";
import { verifyCallback, settleStep, COINS } from "./ssv.mjs";
const { privateKey, publicKey } = generateKeyPairSync("ec", { namedCurve: "prime256v1" });
const now = Date.now();
const sessionId = "a".repeat(48);
const uid = "guest_auth_uid";
const win = { eligible: true, baseCoins: 50, bonusGranted: false };
const session = { uid, adUnit: "12345", createdAt: now-1000, expiresAt: now+10000, steps: [], claimed: false };
const key = async id => id === "1" ? publicKey : null;
function signedQuery(step, patch = {}) {
  const params = new URLSearchParams({ ad_network: "2", ad_unit: session.adUnit, custom_data: sessionId + "." + step,
    reward_amount: "1", reward_item: "ad_credit", timestamp: String(now),
    transaction_id: "c".repeat(30) + String(step), user_id: uid, ...patch });
  const signed = params.toString();
  return "/ssv?" + signed + "&signature=" + sign("sha256", Buffer.from(signed), privateKey).toString("base64url") + "&key_id=1";
}
test("three distinct signed steps, no bonus until the third (out of order allowed)", async () => {
  let state = { ...session, steps: [] };
  for (const step of [2,1,3]) {
    const callback = await verifyCallback(signedQuery(step), key);
    const out = settleStep(state, callback, win, now);
    assert.equal(out.awarded, step === 3 ? COINS : 0);
    state = { ...state, steps: out.steps, claimed: out.awarded === COINS };
    assert.equal(settleStep(state, callback, win, now).awarded, 0);
  }
  assert.deepEqual(state.steps, [1,2,3]);
});
test("reject forged signature, duplicate parameter, wrong player and unit", async () => {
  await assert.rejects(verifyCallback(signedQuery(1).replace("reward_amount=1", "reward_amount=2"), key));
  await assert.rejects(verifyCallback(signedQuery(1).replace("&signature", "&user_id=other&signature"), key));
  const event = await verifyCallback(signedQuery(1), key);
  assert.throws(() => settleStep(session, {...event, uid:"other"}, win, now));
  assert.throws(() => settleStep(session, {...event, adUnit:"999"}, win, now));
  assert.throws(() => settleStep(session, {...event, timestamp:now+20000}, win, now));
  assert.throws(() => settleStep(session, event, {...win, eligible:false}, now));
});
