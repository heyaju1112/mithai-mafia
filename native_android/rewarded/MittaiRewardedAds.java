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
import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.SignalInfo;
import org.godotengine.godot.plugin.UsedByGodot;
import java.util.Collections;
import java.util.Set;

/** Debug-only Google sample rewarded ad. No live monetization or fake rewards. */
public final class MittaiRewardedAds extends GodotPlugin {
    private static final String UNIT = "ca-app-pub-3940256099942544/5224354917";
    private final Handler main = new Handler(Looper.getMainLooper());
    private RewardedAd cached;
    private long loadedAt;
    private boolean initializing, initialized, loading, showing;
    private String pending;

    public MittaiRewardedAds(Godot godot) { super(godot); }

    @Override public String getPluginName() { return "MittaiRewardedAds"; }
    @Override public Set<SignalInfo> getPluginSignals() {
        return Collections.singleton(new SignalInfo("rewarded_result", String.class, Boolean.class, String.class));
    }

    private void result(String token, boolean earned, String status) {
        emitSignal("rewarded_result", token, earned, status);
    }

    @UsedByGodot public void prepare_rewarded() { main.post(this::prepare); }

    @UsedByGodot public void show_rewarded(String token) {
        main.post(() -> {
            if (pending != null || showing) { result(token, false, "busy"); return; }
            pending = token;
            main.postDelayed(() -> {
                if (token.equals(pending) && !showing) finish(token, false, "timeout");
            }, 18000);
            prepare();
        });
    }

    @UsedByGodot public void cancel_rewarded(String token) {
        main.post(() -> {
            if (token.equals(pending) && !showing) {
                pending = null;
            }
        });
    }

    private boolean usable(Activity a) { return a != null && !a.isFinishing() && !a.isDestroyed(); }

    private void failPending(String status) {
        if (pending != null && !showing) finish(pending, false, status);
    }

    private void prepare() {
        Activity a = getActivity();
        if (!usable(a)) { failPending("unavailable"); return; }
        if (showing) return;
        if (!initialized) {
            if (!initializing) {
                initializing = true;
                try {
                    MobileAds.initialize(a, state -> main.post(() -> {
                        initialized = true; initializing = false; prepare();
                    }));
                } catch (RuntimeException error) {
                    initializing = false; failPending("unavailable");
                }
            }
            return;
        }
        if (cached != null && SystemClock.elapsedRealtime() - loadedAt > 3300000L) cached = null;
        if (cached != null) {
            if (pending != null) present(a);
            return;
        }
        if (loading) return;
        loading = true;
        try {
            RewardedAd.load(a, UNIT, new AdRequest.Builder().build(), new RewardedAdLoadCallback() {
                @Override public void onAdLoaded(RewardedAd ad) {
                    loading = false;
                    cached = ad;
                    loadedAt = SystemClock.elapsedRealtime();
                    if (pending != null) prepare();
                }
                @Override public void onAdFailedToLoad(LoadAdError error) {
                    loading = false; cached = null; failPending("unavailable");
                }
            });
        } catch (RuntimeException error) { loading = false; failPending("unavailable"); }
    }

    private void present(Activity a) {
        if (!usable(a) || showing || cached == null || pending == null) return;
        RewardedAd ad = cached;
        cached = null;
        final String token = pending;
        final boolean[] earned = {false};
        showing = true;
        ad.setFullScreenContentCallback(new FullScreenContentCallback() {
            @Override public void onAdDismissedFullScreenContent() {
                finish(token, earned[0], "dismissed");
                prepare(); // Preload only; another explicit tap is required.
            }
            @Override public void onAdFailedToShowFullScreenContent(AdError error) {
                finish(token, false, "unavailable");
            }
        });
        try {
            ad.show(a, reward -> earned[0] = true);
        } catch (RuntimeException error) { finish(token, false, "unavailable"); }
    }

    private void finish(String token, boolean earned, String status) {
        if (!token.equals(pending)) return; // One terminal result per impression.
        pending = null;
        showing = false;
        result(token, earned, status);
    }
}
