package com.knockoutshoppy.mittaicrush;

import android.app.Activity;
import android.os.Handler;
import android.os.Looper;
import android.os.SystemClock;
import com.google.android.gms.ads.AdError;
import com.google.android.gms.ads.AdRequest;
import com.google.android.gms.ads.FullScreenContentCallback;
import com.google.android.gms.ads.LoadAdError;
import com.google.android.gms.ads.MobileAds;
import com.google.android.gms.ads.rewarded.RewardedAd;
import com.google.android.gms.ads.rewarded.RewardedAdLoadCallback;
import com.google.android.gms.ads.rewarded.ServerSideVerificationOptions;
import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.SignalInfo;
import org.godotengine.godot.plugin.UsedByGodot;
import java.util.ArrayDeque;
import java.util.HashSet;
import java.util.Set;

/** Debug-only Google sample rewarded ad. A disclosed three-ad bundle requires one opt-in. */
public final class MittaiRewardedAds extends GodotPlugin {
    private static final String UNIT = "ca-app-pub-3940256099942544/5224354917";
    private static final int CACHE_LIMIT = 2;
    private static final long LOAD_TIMEOUT = 18000;
    private final Handler main = new Handler(Looper.getMainLooper());
    private final ArrayDeque<CachedAd> cache = new ArrayDeque<>();
    private boolean initializing, initialized, loading, showing, preload;
    private Bundle bundle;
    private long loadGeneration, nextPresentationAt;
    private static final class CachedAd {
        final RewardedAd ad;
        final long at = SystemClock.elapsedRealtime();
        CachedAd(RewardedAd ad) { this.ad = ad; }
    }
    private static final class Bundle {
        final String token, userId, sessionId;
        final int firstStep, count;
        int completed;
        boolean cancelled;
        long waitGeneration;
        Bundle(String token, int firstStep, int count, String userId, String sessionId) {
            this.token = token; this.firstStep = firstStep; this.count = count;
            this.userId = userId; this.sessionId = sessionId;
        }
    }
    public MittaiRewardedAds(Godot godot) { super(godot); }
    @Override public String getPluginName() { return "MittaiRewardedAds"; }
    @Override public Set<SignalInfo> getPluginSignals() {
        Set<SignalInfo> signals = new HashSet<>();
        signals.add(new SignalInfo("rewarded_progress", String.class, Integer.class));
        signals.add(new SignalInfo("rewarded_result", String.class, Integer.class, String.class));
        return signals;
    }
    private void result(String token, int count, String status) {
        emitSignal("rewarded_result", token, count, status);
    }
    @UsedByGodot public void prepare_rewarded() {
        main.post(() -> { preload = true; pump(); });
    }
    @UsedByGodot public void show_rewarded_bundle(String token, int firstStep, int count, String userId, String sessionId) {
        main.post(() -> {
            if (bundle != null || showing) { result(token, 0, "busy"); return; }
            if (firstStep < 1 || count < 1 || firstStep + count != 4) { result(token, 0, "invalid"); return; }
            bundle = new Bundle(token, firstStep, count, userId, sessionId);
            preload = true;
            nextPresentationAt = 0;
            armTimeout(bundle);
            pump();
        });
    }
    @UsedByGodot public void cancel_rewarded(String token) {
        main.post(() -> {
            Bundle b = bundle;
            if (b != null && token.equals(b.token)) {
                b.cancelled = true;
                if (!showing) finish(b, "cancelled");
            }
            preload = false;
        });
    }
    private boolean usable(Activity a) { return a != null && !a.isFinishing() && !a.isDestroyed(); }
    private void armTimeout(Bundle b) {
        final long generation = ++b.waitGeneration;
        main.postDelayed(() -> {
            if (bundle == b && !showing && b.waitGeneration == generation) {
                finish(b, "timeout");
            }
        }, LOAD_TIMEOUT);
    }
    private void purgeExpired() {
        while (!cache.isEmpty() && SystemClock.elapsedRealtime() - cache.peek().at > 3300000L) cache.remove();
    }
    private void pump() {
        Activity a = getActivity();
        Bundle b = bundle;
        if (!usable(a)) { if (b != null && !showing) finish(b, "unavailable"); return; }
        if (!initialized) {
            if (!initializing) {
                initializing = true;
                try {
                    MobileAds.initialize(a, state -> main.post(() -> {
                        initialized = true; initializing = false; pump();
                    }));
                } catch (RuntimeException error) {
                    initializing = false; if (b != null) finish(b, "unavailable");
                }
            }
            return;
        }
        purgeExpired();
        if (b != null && !showing) {
            if (b.cancelled) { finish(b, "cancelled"); return; }
            if (b.completed == b.count) { finish(b, "complete"); return; }
            // Wait briefly for the previous fullscreen ad Activity to return.
            long delay = nextPresentationAt - SystemClock.elapsedRealtime();
            if (delay > 0) { main.postDelayed(this::pump, delay); return; }
            if (!cache.isEmpty() && a.hasWindowFocus()) {
                present(a, b, cache.remove().ad);
            } else if (!cache.isEmpty()) {
                // Never launch a fullscreen ad over Home, another app or the lock screen.
                main.postDelayed(() -> { if (bundle == b && !showing) pump(); }, 250);
            }
        }
        if ((preload || bundle != null) && !loading) {
            int wanted = bundle == null ? CACHE_LIMIT : Math.min(CACHE_LIMIT,
                    Math.max(0, bundle.count - bundle.completed - (showing ? 1 : 0)));
            if (cache.size() < wanted) load(a);
        }
    }
    private void load(Activity activity) {
        loading = true;
        long generation = ++loadGeneration;
        // Invalidate a stalled load so a later retry cannot be held hostage by it.
        main.postDelayed(() -> {
            if (loading && loadGeneration == generation) {
                loading = false; loadGeneration++;
                Bundle b = bundle;
                if (b != null && !showing && cache.isEmpty()) finish(b, "timeout");
            }
        }, LOAD_TIMEOUT);
        try {
            RewardedAd.load(activity, UNIT, new AdRequest.Builder().build(), new RewardedAdLoadCallback() {
                @Override public void onAdLoaded(RewardedAd ad) {
                    if (loadGeneration != generation) return;
                    loading = false;
                    if (cache.size() < CACHE_LIMIT) cache.add(new CachedAd(ad));
                    pump();
                }
                @Override public void onAdFailedToLoad(LoadAdError error) {
                    if (loadGeneration != generation) return;
                    loading = false;
                    // Stop on no-fill during the gap; never force another ad after a failure.
                    Bundle b = bundle;
                    if (b != null && !showing && cache.isEmpty()) finish(b, "unavailable");
                }
            });
        } catch (RuntimeException error) {
            loading = false;
            Bundle b = bundle;
            if (b != null && !showing && cache.isEmpty()) finish(b, "unavailable");
        }
    }
    private void present(Activity activity, Bundle b, RewardedAd ad) {
        if (bundle != b || showing || b.cancelled || !usable(activity)) return;
        final int step = b.firstStep + b.completed;
        final boolean[] earned = {false}, terminal = {false};
        showing = true;
        ++b.waitGeneration;
        // A future live unit will use the server-issued session ID, never client coin totals.
        // Test units do not send SSV callbacks to an unconfigured production endpoint.
        if (!b.sessionId.isEmpty()) {
            ad.setServerSideVerificationOptions(new ServerSideVerificationOptions.Builder()
                    .setUserId(b.userId).setCustomData(b.sessionId + "." + step).build());
        }
        ad.setFullScreenContentCallback(new FullScreenContentCallback() {
            @Override public void onAdDismissedFullScreenContent() {
                if (terminal[0] || bundle != b) return;
                terminal[0] = true; showing = false;
                if (earned[0]) {
                    b.completed++;
                    emitSignal("rewarded_progress", b.token, step);
                }
                if (b.cancelled) { finish(b, "cancelled"); return; }
                if (!earned[0]) { finish(b, "dismissed"); return; }
                if (b.completed == b.count) { finish(b, "complete"); return; }
                nextPresentationAt = SystemClock.elapsedRealtime() + 350;
                armTimeout(b);
                main.postDelayed(MittaiRewardedAds.this::pump, 350);
            }
            @Override public void onAdFailedToShowFullScreenContent(AdError error) {
                if (terminal[0] || bundle != b) return;
                terminal[0] = true; showing = false; finish(b, "unavailable");
            }
        });
        try {
            ad.show(activity, reward -> { if (!terminal[0] && bundle == b) earned[0] = true; });
        } catch (RuntimeException error) {
            if (!terminal[0] && bundle == b) {
                terminal[0] = true; showing = false; finish(b, "unavailable");
            }
        }
    }
    private void finish(Bundle b, String status) {
        if (bundle != b) return;
        bundle = null; showing = false; preload = false;
        ++b.waitGeneration;
        result(b.token, b.completed, status);
    }
}
