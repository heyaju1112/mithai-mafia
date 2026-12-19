// Deployment requires a dedicated Firebase project, server-issued win receipts,
// authenticated profiles, and a production rewarded ad unit with SSV configured.
import { initializeApp } from "firebase-admin/app";
import { getFirestore, FieldValue } from "firebase-admin/firestore";
import { onCall, onRequest, HttpsError } from "firebase-functions/v2/https";
import { defineString } from "firebase-functions/params";
import { randomBytes } from "node:crypto";
import { verifyCallback, settleStep, COINS, REQUIRED, validWinReward } from "./ssv.mjs";

initializeApp();
const db = getFirestore();
const unitId = defineString("ADMOB_REWARDED_UNIT_NUMERIC_ID");
const options = { region: "asia-south1", maxInstances: 20 };
const safeId = /^[A-Za-z0-9_-]{1,128}$/;
const sessionIdPattern = /^[a-f0-9]{48}$/;
function uidOf(request) {
  if (!request.auth) throw new HttpsError("unauthenticated", "Sign in to verify rewards.");
  return request.auth.uid;
}
function statusOf(session, coins) {
  return { sessionId: session.id, completedSteps: session.steps, verifiedCount: session.steps.length,
    required: REQUIRED, claimed: session.claimed, baseCoins: session.baseCoins ?? COINS, bonusCoins: session.claimed ? (session.baseCoins ?? COINS) : 0, coins };
}
export const startVictoryAdBundle = onCall(options, async (request) => {
  const uid = uidOf(request);
  const winId = request.data?.winId;
  if (typeof winId !== "string" || !safeId.test(winId)) throw new HttpsError("invalid-argument", "Invalid win.");
  const adUnit = unitId.value();
  if (!/^[0-9]{1,20}$/.test(adUnit) || adUnit === "5224354917") {
    throw new HttpsError("failed-precondition", "A production rewarded unit is not configured.");
  }
  const playerRef = db.collection("players").doc(uid);
  const winRef = playerRef.collection("wins").doc(winId);
  return db.runTransaction(async t => {
    const [winSnap, playerSnap] = await t.getAll(winRef, playerRef);
    const win = winSnap.data();
    if (!playerSnap.exists || !validWinReward(win)) {
      throw new HttpsError("failed-precondition", "No server-confirmed victory.");
    }
    if (win.bonusSession) {
      const s = await t.get(db.collection("rewardAdSessions").doc(win.bonusSession));
      if (!s.exists || s.data().uid !== uid || (s.data().baseCoins ?? COINS) !== win.baseCoins) throw new HttpsError("internal", "Invalid session.");
      if (!s.data().claimed && s.data().expiresAt < Date.now()) throw new HttpsError("failed-precondition", "Reward session expired.");
      return statusOf(s.data(), playerSnap.data().coins);
    }
    if (win.bonusGranted) throw new HttpsError("already-exists", "Bonus already claimed.");
    const id = randomBytes(24).toString("hex");
    const createdAt = Date.now();
    const session = { id, uid, winId, adUnit, baseCoins: win.baseCoins, createdAt, expiresAt: createdAt + 24 * 60 * 60 * 1000,
      steps: [], claimed: false };
    t.create(db.collection("rewardAdSessions").doc(id), session);
    t.update(winRef, { bonusSession: id });
    return statusOf(session, playerSnap.data().coins);
  });
});
export const getVictoryAdBundle = onCall(options, async request => {
  const uid = uidOf(request);
  const id = request.data?.sessionId;
  if (typeof id !== "string" || !sessionIdPattern.test(id)) throw new HttpsError("invalid-argument", "Invalid session.");
  const session = await db.collection("rewardAdSessions").doc(id).get();
  if (!session.exists || session.data().uid !== uid) throw new HttpsError("not-found", "Session not found.");
  const player = await db.collection("players").doc(uid).get();
  return statusOf(session.data(), player.data()?.coins ?? 0);
});
export const admobRewardCallback = onRequest(options, async (req, res) => {
  if (req.method !== "GET") { res.status(405).end(); return; }
  let event;
  try {
    event = await verifyCallback(req.originalUrl);
  } catch {
    res.status(400).send("Invalid SSV callback"); return;
  }
  try {
    await db.runTransaction(async t => {
      // Global transaction ID ensures replays never credit another session.
      const eventRef = db.collection("rewardAdEvents").doc(event.transactionId);
      const sessionRef = db.collection("rewardAdSessions").doc(event.sessionId);
      const [eventSnap, sessionSnap] = await t.getAll(eventRef, sessionRef);
      if (eventSnap.exists) return;
      if (!sessionSnap.exists) throw new Error("Unknown session");
      const session = sessionSnap.data();
      const playerRef = db.collection("players").doc(session.uid);
      const winRef = playerRef.collection("wins").doc(session.winId);
      const [playerSnap, winSnap] = await t.getAll(playerRef, winRef);
      if (!playerSnap.exists || !winSnap.exists || winSnap.data().bonusSession !== session.id) throw new Error("Missing win");
      const outcome = settleStep(session, event, winSnap.data());
      t.create(eventRef, { sessionId: session.id, step: event.step, timestamp: event.timestamp,
        applied: !outcome.duplicate, createdAt: FieldValue.serverTimestamp() });
      if (!outcome.duplicate) {
        t.update(sessionRef, { steps: outcome.steps, claimed: outcome.awarded > 0 });
        if (outcome.awarded > 0) {
          t.update(winRef, { bonusGranted: true, bonusCoins: outcome.awarded });
          t.update(playerRef, { coins: FieldValue.increment(outcome.awarded) });
        }
      }
    });
    res.status(200).send("OK"); // Acknowledge duplicates too; Firestore transaction is atomic.
  } catch (error) {
    // Retry on temporary DB errors; do not issue any reward outside the transaction.
    console.error("Reward settlement failed", error?.code ?? "settlement");
    res.status(503).send("Settlement not completed");
  }
});
