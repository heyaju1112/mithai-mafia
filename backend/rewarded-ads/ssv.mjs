import { verify, createPublicKey } from "node:crypto";

export const COINS = 50; // Legacy one-star default.
export const STAR_COINS = Object.freeze([50, 75, 100]);
export function validWinReward(win) {
  if (!win?.eligible || !STAR_COINS.includes(win.baseCoins)) return false;
  // Older server receipts have no star field and were always worth 50.
  if (win.stars === undefined) return win.baseCoins === COINS;
  return Number.isInteger(win.stars) && win.stars >= 1 && win.stars <= 3 && STAR_COINS[win.stars - 1] === win.baseCoins;
}
export const REQUIRED = 3;
const KEYS = "https://www.gstatic.com/admob/reward/verifier-keys.json";
let knownKeys = new Map();
let lastFetch = 0;
let fetching;

export async function googleKey(keyId) {
  const now = Date.now();
  if (knownKeys.has(keyId) && now - lastFetch < 6 * 60 * 60 * 1000) return knownKeys.get(keyId);
  if (!fetching && (now - lastFetch >= 60_000 || !lastFetch)) {
    fetching = (async () => {
      const response = await fetch(KEYS, { signal: AbortSignal.timeout(5_000) });
      if (!response.ok) throw new Error("Google key fetch failed");
      const value = await response.json();
      const result = new Map(value.keys.map(k => [String(k.keyId), createPublicKey(k.pem)]));
      if (!result.size) throw new Error("Empty keys");
      knownKeys = result;
      lastFetch = Date.now();
    })().finally(() => { fetching = undefined; });
  }
  if (fetching) await fetching;
  return knownKeys.get(keyId);
}

/** Google signs the original query preceding the last signature and key_id fields. */
export async function verifyCallback(originalUrl, getKey = googleKey) {
  const q = originalUrl.slice(originalUrl.indexOf("?") + 1);
  if (!originalUrl.includes("?") || q.length > 8192) throw new Error("Invalid query");
  const match = /^(.+)&signature=([^&]+)&key_id=([0-9]{1,15})$/.exec(q);
  if (!match) throw new Error("Missing signature/key");
  const [, signed, sig, keyId] = match;
  const data = new URLSearchParams(signed);
  const fields = new Set();
  for (const [name] of data) {
    if (fields.has(name) || name === "signature" || name === "key_id") throw new Error("Duplicate parameter");
    fields.add(name);
  }
  const encodedSig = decodeURIComponent(sig);
  if (!/^[A-Za-z0-9_-]+={0,2}$/.test(encodedSig)) throw new Error("Invalid signature encoding");
  const key = await getKey(keyId);
  if (!key || !verify("sha256", Buffer.from(signed, "utf8"), key, Buffer.from(encodedSig, "base64url"))) {
    throw new Error("Invalid signature");
  }
  const value = Object.fromEntries(data);
  const session = /^([a-f0-9]{48})\.([123])$/.exec(value.custom_data ?? "");
  if (!session || !/^[A-Za-z0-9_-]{1,128}$/.test(value.user_id ?? "") ||
      !/^[a-fA-F0-9]{16,128}$/.test(value.transaction_id ?? "") ||
      !/^[0-9]{1,20}$/.test(value.ad_unit ?? "") ||
      !/^[0-9]{1,16}$/.test(value.timestamp ?? "")) {
    throw new Error("Invalid reward identifiers");
  }
  const timestamp = Number(value.timestamp);
  if (!Number.isSafeInteger(timestamp)) throw new Error("Invalid timestamp");
  return { sessionId: session[1], step: Number(session[2]), uid: value.user_id,
    transactionId: value.transaction_id, adUnit: value.ad_unit,
    rewardAmount: value.reward_amount, rewardItem: value.reward_item, timestamp };
}

/** Only a verified callback can reach this pure server-side accounting function. */
export function settleStep(session, event, win, now = Date.now()) {
  if (!session || !validWinReward(win) || (session.baseCoins ?? COINS) !== win.baseCoins ||
      session.uid !== event.uid || session.adUnit !== event.adUnit ||
      event.rewardAmount !== "1" || event.rewardItem !== "ad_credit" ||
      event.timestamp < session.createdAt - 60_000 || event.timestamp > session.expiresAt ||
      event.timestamp > now + 300_000 || ![1, 2, 3].includes(event.step)) {
    throw new Error("Callback is not eligible for this win");
  }
  const steps = new Set(session.steps);
  if (session.claimed || win.bonusGranted || steps.has(event.step)) {
    return { duplicate: true, steps: [...steps].sort(), awarded: 0 };
  }
  steps.add(event.step);
  return { duplicate: false, steps: [...steps].sort(), awarded: steps.size === REQUIRED ? win.baseCoins : 0 };
}
